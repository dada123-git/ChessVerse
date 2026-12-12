-- ChessVerse – Online, Teil 10: Wochen-Rangliste.
-- Nach 001 bis 009 einmal im Supabase-SQL-Editor ausführen (Run).
--
-- Punkte der laufenden Woche (ab Montag 00:00 UTC) aus gewerteten Partien:
-- Sieg 2, Remis 1. Nur lesen, nichts wird gespeichert.

create index if not exists games_ended on public.games (ended_at) where status = 'finished';

create or replace function public.weekly_ranking(p_limit integer default 50)
returns table (player_id uuid, name text, rating integer, games integer,
               wins integer, draws integer, points integer)
language sql stable security definer set search_path = public as $$
  with res as (
    select white_id as p, case result when '1-0' then 2 when '1/2-1/2' then 1 else 0 end as pts
      from games
     where status = 'finished' and rated and white_id is not null
       and ended_at >= date_trunc('week', now()) and coalesce(array_length(moves, 1), 0) >= 2
    union all
    select black_id, case result when '0-1' then 2 when '1/2-1/2' then 1 else 0 end
      from games
     where status = 'finished' and rated and black_id is not null
       and ended_at >= date_trunc('week', now()) and coalesce(array_length(moves, 1), 0) >= 2
  )
  select pr.id, pr.name, pr.rating, count(*)::int,
         (count(*) filter (where res.pts = 2))::int,
         (count(*) filter (where res.pts = 1))::int,
         sum(res.pts)::int as points
    from res join profiles pr on pr.id = res.p
   group by pr.id, pr.name, pr.rating
   order by points desc, 5 desc, pr.rating desc
   limit least(greatest(p_limit, 1), 100);
$$;

grant execute on function public.weekly_ranking(integer) to authenticated;
revoke execute on function public.weekly_ranking(integer) from anon, public;
