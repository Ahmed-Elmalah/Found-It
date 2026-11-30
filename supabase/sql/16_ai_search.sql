-- =====================================================================
-- FOUND IT - 16: AI Smart Search (Story #7)
--
-- The user describes what they lost (or found) in their own words. The
-- Edge Function "ai-search" asks Gemini to turn the text into filters +
-- a draft report, then calls smart_search_reports() here to find the
-- best reports, ranked by MEANING (same embeddings as smart matching).
--
--   A) ai_search_usage + ai_search_consume()   daily limit per user (20)
--   B) smart_search_reports()                  filters + ranking by meaning
--   C) photos optional for LOST reports        found: 1..4, lost: 0..4
--
-- Nothing here is callable from the app: only the Edge Function
-- (service role) uses A and B.
--
-- Run AFTER 14. Safe to run again.
-- =====================================================================


-- =====================================================================
-- PART A: daily limit
-- =====================================================================
create table if not exists public.ai_search_usage (
  user_id   uuid not null references public.profiles (id) on delete cascade,
  day       date not null,
  count     int  not null default 0,
  primary key (user_id, day)
);

alter table public.ai_search_usage enable row level security;
revoke all on public.ai_search_usage from anon, authenticated;
-- no policies on purpose: only the Edge Function (service role) touches it.

-- ---------------------------------------------------------------------
-- ai_search_consume(user, limit) -> searches left today after this one,
--   or -1 when the limit is already reached (nothing is counted then).
--   "Today" = Cairo time.
-- ---------------------------------------------------------------------
create or replace function public.ai_search_consume(
  p_user_id      uuid,
  p_daily_limit  int default 20
)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count int;
begin
  insert into public.ai_search_usage as u (user_id, day, count)
  values (p_user_id, (now() at time zone 'Africa/Cairo')::date, 1)
  on conflict (user_id, day) do update
    set count = u.count + 1
    where u.count < p_daily_limit
  returning u.count into v_count;

  if v_count is null then
    return -1;
  end if;
  return greatest(p_daily_limit - v_count, 0);
end;
$$;


-- =====================================================================
-- PART B: smart search
-- =====================================================================

-- ---------------------------------------------------------------------
-- smart_search_reports(...) -> report_details rows (same shape as
-- search_reports, so the app reuses its ReportModel).
--
-- Must match (hard filters):
--   city, active/matching, not deleted, not mine,
--   type (when given), category (when given)
-- Ranked by (soft, 0..100):
--   meaning  60  query embedding vs report text embedding
--                (keywords when there is no embedding)
--   area     20  the report is in one of the areas the user mentioned
--   date     20  inside the user's date range = 20, then less per day
--                outside it, 0 after 7 days
-- p_query_embedding: '[0.12, -0.03, ...]' (768 numbers) from the Edge
-- Function, built the same way as the report embeddings.
-- ---------------------------------------------------------------------
create or replace function public.smart_search_reports(
  p_city_id          uuid,
  p_type             text   default null,
  p_category_id      uuid   default null,
  p_area_ids         uuid[] default null,
  p_date_from        date   default null,
  p_date_to          date   default null,
  p_query_embedding  text   default null,
  p_query_text       text   default null,
  p_exclude_user     uuid   default null,
  p_limit            int    default 20
)
returns setof public.report_details
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_q    extensions.vector(768);
  v_from date := coalesce(p_date_from, p_date_to);
  v_to   date := coalesce(p_date_to, p_date_from);
begin
  if p_query_embedding is not null and btrim(p_query_embedding) <> '' then
    v_q := p_query_embedding::extensions.vector(768);
  end if;

  return query
  select d.*
  from public.report_details d
  join public.reports r on r.id = d.id
  where d.city_id = p_city_id
    and d.deleted_at is null
    and d.status in ('active', 'matching')
    and (p_type is null or d.type = p_type)
    and (p_category_id is null or d.category_id = p_category_id)
    and (p_exclude_user is null or d.user_id <> p_exclude_user)
  order by
    (
      60 * case
             when v_q is not null and r.text_embedding is not null then
               public._text_cos_to_score(1 - (r.text_embedding operator(extensions.<=>) v_q))
             else
               public._keyword_similarity(
                 coalesce(p_query_text, ''),
                 r.title || ' ' || coalesce(r.description, ''))
           end
      + 20 * case
               when p_area_ids is not null and cardinality(p_area_ids) > 0
                    and d.area_id = any (p_area_ids) then 1
               else 0
             end
      + 20 * case
               when v_from is null then 0
               when d.item_date between least(v_from, v_to) and greatest(v_from, v_to) then 1
               else greatest(0, 1 - least(abs(d.item_date - v_from),
                                          abs(d.item_date - v_to)) / 7.0)
             end
    ) desc,
    d.created_at desc
  limit least(greatest(p_limit, 1), 50);
end;
$$;


-- =====================================================================
-- PART C: photos are optional for LOST reports
--   (people rarely have a photo of what they lost; a found item can
--    always be photographed)
-- =====================================================================
do $$
declare
  c text;
begin
  -- drop the old "cardinality(images) between 1 and 4" check, whatever its name is
  for c in
    select con.conname
    from pg_constraint con
    where con.conrelid = 'public.reports'::regclass
      and con.contype = 'c'
      and pg_get_constraintdef(con.oid) like '%cardinality(images)%'
  loop
    execute format('alter table public.reports drop constraint %I', c);
  end loop;
end;
$$;

alter table public.reports add constraint reports_images_check
  check (
    (type = 'found' and cardinality(images) between 1 and 4)
    or (type = 'lost' and cardinality(images) between 0 and 4)
  );


-- =====================================================================
-- PART D: permissions
-- =====================================================================
revoke execute on function public.ai_search_consume(uuid, int) from public, anon, authenticated;
revoke execute on function public.smart_search_reports(uuid, text, uuid, uuid[], date, date, text, text, uuid, int)
  from public, anon, authenticated;

grant execute on function public.ai_search_consume(uuid, int) to service_role;
grant execute on function public.smart_search_reports(uuid, text, uuid, uuid[], date, date, text, text, uuid, int)
  to service_role;


-- =====================================================================
-- PART E: quick checks (run these after the file)
-- =====================================================================
-- the new photo rule (expect: found=1..4, lost=0..4)
-- select pg_get_constraintdef(oid) from pg_constraint where conname = 'reports_images_check';
--
-- the search with keywords only (pick your city id from public.cities)
-- select title, type from public.smart_search_reports(
--   (select id from public.cities where name_en = 'Cairo'),
--   p_type => 'found', p_query_text => 'محفظة بني');
