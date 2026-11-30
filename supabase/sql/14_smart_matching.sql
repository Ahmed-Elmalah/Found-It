-- =====================================================================
-- FOUND IT - 14: Smart matching (Story #2 upgrade)
--
-- Before: any Lost + Found report with the same category + city + date
--         within 3 days became a match (the title was never read), so a
--         brown wallet matched every wallet in Cairo that week.
--
-- After:  a match needs a real score (0..100) built from:
--           text   what the reports say (title + description + category)
--                  - AI: Gemini embeddings (understands meaning, Arabic and
--                    English together: "موبايل" ~ "iPhone")
--                  - fallback: Arabic-aware keywords when there is no
--                    embedding yet (Gemini down / no key)
--           image  how the photos look (Gemini multimodal embeddings),
--                  only when BOTH reports have photos
--           date   how close the two dates are (up to 7 days)
--           area   same area or not
--         category + city must still be the same.
--         Below the minimum score -> no match at all.
--
-- Flow:
--   report created / edited
--     -> trigger sends the report id to the Edge Function "embed-report"
--        (pg_net, async, same secret as send-push)
--     -> embed-report asks Gemini for the text + image embeddings,
--        saves them, then calls find_matches_for_report(report_id)
--   If the webhook secret is missing, the trigger runs the keyword
--   matching right away so matching never stops.
--
-- Needs:
--   - Vault secret 'webhook_secret' (already there for send-push)
--   - Edge Function secrets: GEMINI_API_KEY, WEBHOOK_SECRET
--   - Deploy supabase/functions/embed-report with "Verify JWT" OFF
--
-- Run AFTER 01 .. 13. Safe to run again.
-- =====================================================================


-- =====================================================================
-- PART A: schema
-- =====================================================================

create extension if not exists vector with schema extensions;
create extension if not exists pg_net;

-- 768 numbers per embedding (gemini-embedding-2, output_dimensionality 768)
alter table public.reports
  add column if not exists text_embedding  extensions.vector(768),
  add column if not exists image_embedding extensions.vector(768),
  add column if not exists embedded_at     timestamptz;


-- =====================================================================
-- PART B: helpers (scoring)
-- =====================================================================

-- ---------------------------------------------------------------------
-- The 3 numbers to tune after testing
-- ---------------------------------------------------------------------
-- minimum score for a match to be created
create or replace function public._match_min_score()
returns int
language sql
immutable
set search_path = ''
as $$ select 55 $$;

-- Gemini TEXT cosine similarity -> 0..1
--   Measured on real reports (2026-11-30). Only same-category pairs are
--   ever compared, and the category name is part of the text, so:
--     different items, same category   0.75 .. 0.83   -> ~0
--     same kind of item                0.88 .. 0.90   -> ~0.5
--     same item / same words           0.95 .. 1.00   -> 1
--   so 0.82 .. 0.95 is stretched to 0 .. 1
create or replace function public._text_cos_to_score(p_cos double precision)
returns numeric
language sql
immutable
set search_path = ''
as $$
  select greatest(0, least(1, (coalesce(p_cos, 0) - 0.82) / 0.13))::numeric;
$$;

-- Gemini IMAGE cosine similarity -> 0..1
--   unrelated photos 0.42 .. 0.61 (photos of people up to ~0.76),
--   two different photos of the same kind of item ~0.5 (not reliable),
--   the same / near-identical photo ~1.0
--   so only clearly similar photos count: 0.70 .. 0.95 -> 0 .. 1
create or replace function public._image_cos_to_score(p_cos double precision)
returns numeric
language sql
immutable
set search_path = ''
as $$
  select greatest(0, least(1, (coalesce(p_cos, 0) - 0.70) / 0.25))::numeric;
$$;

drop function if exists public._cosine_to_score(double precision);


-- ---------------------------------------------------------------------
-- Arabic-aware text normalization
--   أ إ آ ٱ -> ا   ى -> ي   ة -> ه   ؤ -> و   ئ -> ي
--   removes tashkeel + tatweel, punctuation, lower-cases English
-- ---------------------------------------------------------------------
create or replace function public._normalize_text(p_text text)
returns text
language sql
immutable
set search_path = ''
as $$
  select btrim(regexp_replace(
           regexp_replace(
             translate(lower(coalesce(p_text, '')), 'أإآٱىةؤئ', 'اااايهوي'),
             '[ً-ٰٟـ]', '', 'g'),
           '[^0-9a-zء-ي٠-٩]+', ' ', 'g'));
$$;


-- ---------------------------------------------------------------------
-- Keywords of a text: normalized words, "ال" removed, stop words removed
-- ---------------------------------------------------------------------
create or replace function public._keywords(p_text text)
returns text[]
language sql
immutable
set search_path = ''
as $$
  select coalesce(array_agg(distinct t.w), '{}')
  from (
    select case
             when w like 'وال%' and char_length(w) > 5 then substr(w, 4)
             when w like 'ال%'  and char_length(w) > 4 then substr(w, 3)
             else w
           end as w
    from unnest(string_to_array(public._normalize_text(p_text), ' ')) as w
  ) t
  where char_length(t.w) >= 2
    and t.w not in (
      -- Arabic (already normalized)
      'في', 'من', 'علي', 'الي', 'عن', 'مع', 'او', 'ثم', 'هو', 'هي', 'انا',
      'كان', 'كانت', 'فيه', 'فيها', 'بتاع', 'بتاعه', 'بتاعتي', 'لون', 'ده', 'دي',
      'لقيت', 'ضاع', 'ضاعت', 'مني', 'يوم', 'عند', 'جنب', 'قدام',
      -- English
      'the', 'an', 'of', 'in', 'on', 'at', 'to', 'for', 'with', 'and', 'or',
      'my', 'is', 'it', 'its', 'was', 'this', 'that', 'lost', 'found', 'near'
    );
$$;


-- ---------------------------------------------------------------------
-- Keyword similarity 0..1 = shared keywords / keywords of the shorter text
-- ---------------------------------------------------------------------
create or replace function public._keyword_similarity(p_a text, p_b text)
returns numeric
language sql
immutable
set search_path = ''
as $$
  with k as (
    select public._keywords(p_a) as ka, public._keywords(p_b) as kb
  )
  select case
           when cardinality(ka) = 0 or cardinality(kb) = 0 then 0
           else (select count(*) from unnest(ka) w where w = any (kb))::numeric
                / least(cardinality(ka), cardinality(kb))
         end
  from k;
$$;


-- ---------------------------------------------------------------------
-- Score of one Lost/Found pair, with every part (for debugging)
--   text 55 + date 25 + area 20                       (0 .. 100)
--   + photo bonus up to 15 when both photos look alike (capped at 100)
--   Photos never LOWER the score: two different photos of the same item
--   look as different to Gemini as two unrelated items.
-- ---------------------------------------------------------------------
create or replace function public._match_breakdown(a public.reports, b public.reports)
returns jsonb
language plpgsql
stable
set search_path = ''
as $$
declare
  v_text        numeric;
  v_text_source text;
  v_image       numeric;
  v_date        numeric;
  v_area        numeric;
  v_score       numeric;
begin
  if a.text_embedding is not null and b.text_embedding is not null then
    v_text := public._text_cos_to_score(
      1 - (a.text_embedding operator(extensions.<=>) b.text_embedding));
    v_text_source := 'ai';
  else
    v_text := public._keyword_similarity(
      a.title || ' ' || coalesce(a.description, ''),
      b.title || ' ' || coalesce(b.description, ''));
    v_text_source := 'keywords';
  end if;

  if a.image_embedding is not null and b.image_embedding is not null then
    v_image := public._image_cos_to_score(
      1 - (a.image_embedding operator(extensions.<=>) b.image_embedding));
  end if;

  v_date := greatest(0, 1 - abs(a.item_date - b.item_date) / 7.0);
  v_area := case when a.area_id = b.area_id then 1 else 0 end;

  v_score := 55 * v_text + 25 * v_date + 20 * v_area + 15 * coalesce(v_image, 0);

  return jsonb_build_object(
    'score',       least(100, round(v_score))::int,
    'text',        round(v_text, 2),
    'text_source', v_text_source,
    'image',       round(v_image, 2),
    'date',        round(v_date, 2),
    'area',        v_area
  );
end;
$$;


-- =====================================================================
-- PART C: the match engine
-- =====================================================================

-- ---------------------------------------------------------------------
-- find_matches_for_report(report) -> how many NEW matches were created
--   Candidates: opposite type, same category + city, other user,
--   active/matching, not deleted, dates within 7 days.
--   A pair scoring >= _match_min_score() becomes an 'auto' match.
--   An existing untouched 'potential' auto match gets its score updated.
--   Blocked users are skipped by the matches_set_claim_status trigger (12).
--   Called by the Edge Function (service role) and by the triggers below.
-- ---------------------------------------------------------------------
create or replace function public.find_matches_for_report(p_report_id uuid)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  r          public.reports;
  o          public.reports;
  v_score    int;
  v_inserted boolean;
  v_new      int := 0;
begin
  select * into r from public.reports where id = p_report_id;

  if not found or r.deleted_at is not null or r.status not in ('active', 'matching') then
    return 0;
  end if;

  for o in
    select x.*
    from public.reports x
    where x.type <> r.type
      and x.category_id = r.category_id
      and x.city_id = r.city_id
      and x.user_id <> r.user_id
      and x.deleted_at is null
      and x.status in ('active', 'matching')
      and abs(x.item_date - r.item_date) <= 7
  loop
    v_score := (public._match_breakdown(r, o) ->> 'score')::int;
    continue when v_score < public._match_min_score();

    v_inserted := null;
    insert into public.matches as mt
      (lost_report_id, found_report_id, lost_user_id, found_user_id, similarity, source)
    values (
      case when r.type = 'lost'  then r.id      else o.id      end,
      case when r.type = 'found' then r.id      else o.id      end,
      case when r.type = 'lost'  then r.user_id else o.user_id end,
      case when r.type = 'found' then r.user_id else o.user_id end,
      v_score,
      'auto'
    )
    on conflict (lost_report_id, found_report_id) do update
      set similarity = excluded.similarity
      where mt.source = 'auto'
        and mt.status = 'potential'
    returning (mt.xmax = 0) into v_inserted;

    if v_inserted then
      v_new := v_new + 1;
    end if;

    perform public._refresh_report_status(o.id);
  end loop;

  perform public._refresh_report_status(r.id);
  return v_new;
end;
$$;


-- ---------------------------------------------------------------------
-- Ask the Edge Function "embed-report" to embed one report (async).
--   Returns false when it could not be sent (no secret / pg_net error),
--   so the caller can fall back to keyword matching right away.
-- ---------------------------------------------------------------------
create or replace function public._request_report_embedding(p_report_id uuid)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_secret text;
begin
  select s.decrypted_secret into v_secret
  from vault.decrypted_secrets s
  where s.name = 'webhook_secret'
  limit 1;

  if v_secret is null then
    raise warning 'embed-report: Vault secret "webhook_secret" is missing';
    return false;
  end if;

  perform net.http_post(
    url := 'https://hvhjddtfojwojqiubknu.supabase.co/functions/v1/embed-report',
    body := jsonb_build_object('report_id', p_report_id),
    headers := jsonb_build_object(
      'Content-Type',     'application/json',
      'x-webhook-secret', v_secret
    ),
    timeout_milliseconds := 30000
  );
  return true;
exception when others then
  raise warning 'embed-report request failed: %', sqlerrm;
  return false;
end;
$$;


-- ---------------------------------------------------------------------
-- Trigger: a report is created or something that matters is edited
--   -> embed it (the Edge Function then runs the matching)
--   -> no secret: keyword matching right now
--   (replaces the old "same category + city + 3 days" engine from 09)
-- ---------------------------------------------------------------------
create or replace function public.find_matches_for_new_report()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.deleted_at is not null or new.status not in ('active', 'matching') then
    return new;
  end if;

  if tg_op = 'UPDATE' and
     (new.title, new.description, new.category_id, new.city_id,
      new.area_id, new.item_date, new.images)
     is not distinct from
     (old.title, old.description, old.category_id, old.city_id,
      old.area_id, old.item_date, old.images) then
    return new;
  end if;

  if not public._request_report_embedding(new.id) then
    perform public.find_matches_for_report(new.id);
  end if;

  return new;
end;
$$;

drop trigger if exists reports_find_matches on public.reports;
create trigger reports_find_matches
  after insert on public.reports
  for each row execute function public.find_matches_for_new_report();

-- re-match after an edit (status / embedding updates do NOT fire it)
drop trigger if exists reports_rematch_on_edit on public.reports;
create trigger reports_rematch_on_edit
  after update of title, description, category_id, city_id, area_id, item_date, images
  on public.reports
  for each row execute function public.find_matches_for_new_report();


-- =====================================================================
-- PART D: one-time tools (run by Ahmed in the SQL Editor)
-- =====================================================================

-- ---------------------------------------------------------------------
-- Embed the reports that have no embedding yet (newest first).
--   select public.request_missing_embeddings();      -- 20 at a time
--   Run it again until it returns 0.
-- ---------------------------------------------------------------------
create or replace function public.request_missing_embeddings(p_limit int default 20)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
  v_n  int := 0;
begin
  for v_id in
    select r.id
    from public.reports r
    where r.deleted_at is null
      and r.status in ('active', 'matching')
      and r.embedded_at is null
    order by r.created_at desc
    limit greatest(p_limit, 1)
  loop
    if public._request_report_embedding(v_id) then
      v_n := v_n + 1;
    end if;
  end loop;
  return v_n;
end;
$$;


-- ---------------------------------------------------------------------
-- Re-score the old auto matches nobody touched yet (no messages, claim not
-- answered). Weak ones (below the minimum) are closed quietly (no
-- notification), the others get the new score.
--   select public.rescore_auto_matches();   -- after the embeddings are in
-- ---------------------------------------------------------------------
create or replace function public.rescore_auto_matches()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  m          public.matches;
  a          public.reports;
  b          public.reports;
  v_score    int;
  v_closed   int := 0;
  v_updated  int := 0;
begin
  for m in
    select * from public.matches
    where source = 'auto'
      and status = 'potential'
      and last_message_at is null
      and claim_status in ('not_required', 'pending')
  loop
    select * into a from public.reports where id = m.lost_report_id;
    select * into b from public.reports where id = m.found_report_id;
    v_score := (public._match_breakdown(a, b) ->> 'score')::int;

    if v_score < public._match_min_score() then
      update public.matches set status = 'rejected' where id = m.id;
      perform public._refresh_report_status(m.lost_report_id);
      perform public._refresh_report_status(m.found_report_id);
      v_closed := v_closed + 1;
    else
      update public.matches set similarity = v_score where id = m.id;
      v_updated := v_updated + 1;
    end if;
  end loop;

  return jsonb_build_object('closed', v_closed, 'updated', v_updated);
end;
$$;


-- ---------------------------------------------------------------------
-- Debug: why do these two reports match (or not)?
--   select public.debug_match('<lost report id>', '<found report id>');
-- ---------------------------------------------------------------------
create or replace function public.debug_match(p_report_a uuid, p_report_b uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  a public.reports;
  b public.reports;
begin
  select * into a from public.reports where id = p_report_a;
  select * into b from public.reports where id = p_report_b;
  if a.id is null or b.id is null then
    raise exception 'Report not found' using errcode = 'P0002';
  end if;
  return public._match_breakdown(a, b)
         || jsonb_build_object('min_score', public._match_min_score());
end;
$$;


-- =====================================================================
-- PART E: permissions - nothing here is callable from the app
-- =====================================================================
revoke execute on function public._match_min_score()                          from public, anon, authenticated;
revoke execute on function public._text_cos_to_score(double precision)        from public, anon, authenticated;
revoke execute on function public._image_cos_to_score(double precision)       from public, anon, authenticated;
revoke execute on function public._normalize_text(text)                       from public, anon, authenticated;
revoke execute on function public._keywords(text)                             from public, anon, authenticated;
revoke execute on function public._keyword_similarity(text, text)             from public, anon, authenticated;
revoke execute on function public._match_breakdown(public.reports, public.reports) from public, anon, authenticated;
revoke execute on function public.find_matches_for_report(uuid)               from public, anon, authenticated;
revoke execute on function public._request_report_embedding(uuid)             from public, anon, authenticated;
revoke execute on function public.find_matches_for_new_report()               from public, anon, authenticated;
revoke execute on function public.request_missing_embeddings(int)             from public, anon, authenticated;
revoke execute on function public.rescore_auto_matches()                      from public, anon, authenticated;
revoke execute on function public.debug_match(uuid, uuid)                     from public, anon, authenticated;

-- the Edge Function uses the service role
grant execute on function public.find_matches_for_report(uuid) to service_role;


-- =====================================================================
-- PART F: quick checks (run these after the file)
-- =====================================================================
-- select public._normalize_text('المحفظة البنّى، فيها بطاقة!');   -- 'المحفظه البني فيها بطاقه'
-- select public._keywords('محفظة بنى جلد فيها ٢٠٠ جنيه');
-- select public._keyword_similarity('محفظة جلد بني', 'brown wallet - محفظه بنى');
-- select count(*) filter (where embedded_at is not null) as embedded, count(*) from public.reports;
