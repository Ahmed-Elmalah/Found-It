-- =====================================================================
-- 17_smart_search_relevance.sql  (Story #7, AI Smart Search)
--
-- Problem (found while testing): smart_search_reports() had no minimum
-- relevance. Area and date only rank the results, so after removing the
-- category chip the search listed EVERY found report in the city
-- ("arm" in El Marg, "disha" in Heliopolis... for a brown wallet).
--
-- Fix: a report must be about the same thing as the description:
--   - category given  -> the category already guarantees that (no change)
--   - no category     -> meaning score must be > 0
--                        (text cosine > 0.82, the same calibration as the
--                         match engine: different items of the same
--                         category are 0.75 .. 0.83)
--                        or, for a report without an embedding, at least
--                        one shared keyword
-- Area and date still only RANK (an item lost in the metro can be found
-- in another area, and reported a few days later).
--
-- Run once after 16. Safe to run again. Same signature, so the grants
-- from 16 stay.
-- =====================================================================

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
  v_q         extensions.vector(768);
  v_from      date := coalesce(p_date_from, p_date_to);
  v_to        date := coalesce(p_date_to, p_date_from);
  v_has_query boolean;
begin
  if p_query_embedding is not null and btrim(p_query_embedding) <> '' then
    v_q := p_query_embedding::extensions.vector(768);
  end if;

  -- Nothing to compare with (no embedding, no text): don't drop anything.
  v_has_query := v_q is not null
                 or cardinality(public._keywords(coalesce(p_query_text, ''))) > 0;

  return query
  with scored as (
    select
      d.id,
      d.created_at,
      case
        when v_q is not null and r.text_embedding is not null then
          public._text_cos_to_score(1 - (r.text_embedding operator(extensions.<=>) v_q))
        else
          public._keyword_similarity(
            coalesce(p_query_text, ''),
            r.title || ' ' || coalesce(r.description, ''))
      end as meaning,
      case
        when p_area_ids is not null and cardinality(p_area_ids) > 0
             and d.area_id = any (p_area_ids) then 1
        else 0
      end as area,
      case
        when v_from is null then 0
        when d.item_date between least(v_from, v_to) and greatest(v_from, v_to) then 1
        else greatest(0, 1 - least(abs(d.item_date - v_from),
                                   abs(d.item_date - v_to)) / 7.0)
      end as date_score
    from public.report_details d
    join public.reports r on r.id = d.id
    where d.city_id = p_city_id
      and d.deleted_at is null
      and d.status in ('active', 'matching')
      and (p_type is null or d.type = p_type)
      and (p_category_id is null or d.category_id = p_category_id)
      and (p_exclude_user is null or d.user_id <> p_exclude_user)
  )
  select d.*
  from scored s
  join public.report_details d on d.id = s.id
  where p_category_id is not null
     or not v_has_query
     or s.meaning > 0
  order by 60 * s.meaning + 20 * s.area + 20 * s.date_score desc,
           s.created_at desc
  limit least(greatest(p_limit, 1), 50);
end;
$$;

-- (same as 16, in case this file runs on its own)
revoke execute on function public.smart_search_reports(uuid, text, uuid, uuid[], date, date, text, text, uuid, int)
  from public, anon, authenticated;
grant execute on function public.smart_search_reports(uuid, text, uuid, uuid[], date, date, text, text, uuid, int)
  to service_role;


-- =====================================================================
-- Quick checks (run these after the file; Cairo, keywords only)
-- =====================================================================
-- 1) no category + "brown wallet": only wallet-like reports (or nothing)
-- select title, type from public.smart_search_reports(
--   (select id from public.cities where name_en = 'Cairo'),
--   p_type => 'found', p_query_text => 'محفظة بني');
--
-- 2) same search WITH the Wallets category: every found wallet, best first
-- select title, type from public.smart_search_reports(
--   (select id from public.cities where name_en = 'Cairo'),
--   p_type => 'found',
--   p_category_id => (select id from public.categories where name_en = 'Wallets'),
--   p_query_text => 'محفظة بني');
