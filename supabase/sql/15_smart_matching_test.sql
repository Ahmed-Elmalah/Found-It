-- =====================================================================
-- FOUND IT - 15: Smart matching test (run AFTER 14)
--
-- Uses the 2 oldest users, same as 10 and 13. Nothing to edit.
-- Run the whole block at once. It ENDS WITH AN ERROR ON PURPOSE:
-- the error undoes everything (no test data is left, no Gemini call is
-- made) and its message shows the results.
--
-- Inside one transaction the Edge Function can't run, so this tests the
-- KEYWORD fallback path (no embeddings) + the score + the threshold +
-- re-matching after an edit. The AI path was checked on live data with
-- debug_match.
--
-- Expected message:
--   TEST OK | normalize=ok | keywords ar/en=ok | same wallet matched=yes (score 100) |
--   text source=keywords | different item same category matched=no (score 45) |
--   after edit matched=yes | same user matched=no | weak debug score=45
-- Any OTHER error = something is wrong -> send it to Claude.
-- =====================================================================
do $$
declare
  v_a         uuid;   -- user A: lost things
  v_b         uuid;   -- user B: found things
  v_cairo     uuid;
  v_maadi     uuid;
  v_wallet    uuid;
  v_found     public.report_details;
  v_lost_same public.report_details;
  v_lost_diff public.report_details;
  v_own_lost  public.report_details;
  v_dummy     public.report_details;
  v_norm      text;
  v_kw        numeric;
  v_same      public.matches;
  v_diff_n    int;
  v_edit_n    int;
  v_own_n     int;
  v_debug     jsonb;
  v_weak      jsonb;
begin
  select id into v_a from public.profiles order by created_at limit 1;
  select id into v_b from public.profiles order by created_at offset 1 limit 1;
  if v_b is null then
    raise exception 'Create 2 test users first (Authentication -> Users -> Add user)';
  end if;

  select id into v_cairo   from public.cities     where name_en = 'Cairo';
  select id into v_wallet  from public.categories where name_en = 'Wallets';
  select id into v_maadi   from public.areas where city_id = v_cairo and name_en = 'Maadi';

  -- 1) helpers ----------------------------------------------------------
  v_norm := public._normalize_text('المحفظة البنّى، فيها بطاقة!');
  v_kw   := public._keyword_similarity('محفظة جلد بنى', 'المحفظه البني الجلد - brown');

  execute 'set local role authenticated';

  -- 2) B found a brown leather wallet in Maadi --------------------------
  perform set_config('request.jwt.claims',
    json_build_object('sub', v_b, 'role', 'authenticated')::text, true);

  v_found := public.create_report(
    'found', 'محفظة جلد بني', v_wallet, v_cairo, v_maadi,
    array['https://example.com/f.jpg'], current_date,
    p_description => 'لقيتها في محطة مترو المعادي');

  -- B's own lost report in the same category (must never match B's found)
  v_own_lost := public.create_report(
    'lost', 'محفظه بنى جلد', v_wallet, v_cairo, v_maadi,
    array['https://example.com/o.jpg'], current_date);

  -- 3) A lost the same wallet (other words) + an unrelated wallet item --
  perform set_config('request.jwt.claims',
    json_build_object('sub', v_a, 'role', 'authenticated')::text, true);

  v_lost_same := public.create_report(
    'lost', 'المحفظة البنى الجلد', v_wallet, v_cairo, v_maadi,
    array['https://example.com/a.jpg'], current_date,
    p_description => 'ضاعت مني في المترو');

  v_lost_diff := public.create_report(
    'lost', 'ميدالية مفاتيح حمرا', v_wallet, v_cairo, v_maadi,
    array['https://example.com/k.jpg'], current_date);

  -- 4) run the engine (the Edge Function would do this) -----------------
  execute 'reset role';
  perform public.find_matches_for_report(v_lost_same.id);
  perform public.find_matches_for_report(v_lost_diff.id);
  perform public.find_matches_for_report(v_own_lost.id);

  select * into v_same from public.matches
   where lost_report_id = v_lost_same.id and found_report_id = v_found.id;

  select count(*) into v_diff_n from public.matches
   where lost_report_id = v_lost_diff.id and found_report_id = v_found.id;

  select count(*) into v_own_n from public.matches
   where lost_report_id = v_own_lost.id and found_report_id = v_found.id;

  v_debug := public.debug_match(v_lost_same.id, v_found.id);
  v_weak  := public.debug_match(v_lost_diff.id, v_found.id);

  -- 5) A edits the unrelated report into the same wallet -> re-match ----
  execute 'set local role authenticated';
  perform set_config('request.jwt.claims',
    json_build_object('sub', v_a, 'role', 'authenticated')::text, true);

  v_dummy := public.update_report(v_lost_diff.id, p_title => 'محفظة بني جلد');

  execute 'reset role';
  perform public.find_matches_for_report(v_lost_diff.id);

  select count(*) into v_edit_n from public.matches
   where lost_report_id = v_lost_diff.id and found_report_id = v_found.id;

  raise exception
    'TEST OK | normalize=% | keywords ar/en=% | same wallet matched=% (score %) | text source=% | different item same category matched=% (score %) | after edit matched=% | same user matched=% | weak debug score=%',
    case when v_norm = 'المحفظه البني فيها بطاقه' then 'ok' else 'WRONG: ' || v_norm end,
    case when v_kw >= 0.99 then 'ok' else 'WRONG: ' || v_kw end,
    case when v_same.id is not null then 'yes' else 'NO' end,
    coalesce(v_same.similarity::text, '-'),
    v_debug ->> 'text_source',
    case when v_diff_n = 0 then 'no' else 'YES' end,
    v_weak ->> 'score',
    case when v_edit_n = 1 then 'yes' else 'NO' end,
    case when v_own_n = 0 then 'no' else 'YES' end,
    v_weak ->> 'score';
end;
$$;
