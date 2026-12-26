-- ChessRegent 024: Neue Ranglisten.
-- Ausführen im Supabase-SQL-Editor, nach 023. Einmal komplett „Run“.
--
-- Nur Lese-Funktionen, vorhandene Daten bleiben unverändert:
-- - leaderboard: Elo je Bedenkzeit, Punkte (Woche, letzte Woche, Monat) und
--   Rätsel, jeweils weltweit, im eigenen Land, unter Freunden oder im Clan.
--   Liefert die besten Plätze und immer auch den eigenen Platz mit Nachbarn.
-- - clan_leaderboard: Clans nach Punkten der Woche.
-- - bot_settings.in_ranking: Sollen Bots in den Ranglisten stehen?
--   Standard: nein. Umschalten in der App (nur Besitzer): Profil → Konto →
--   „Online-Gegner (Bots)“.

alter table public.bot_settings add column if not exists in_ranking boolean not null default false;

-- p_board: bullet, blitz, rapid, week, last_week, month, puzzle, rush
-- p_scope: world, country, friends, clan
create or replace function public.leaderboard(
  p_board text, p_scope text default 'world', p_top integer default 50)
returns table (place integer, total integer, player_id uuid, name text, country text,
               avatar text, avatar_color integer, rating integer, games_played integer,
               value integer, games integer, wins integer, draws integer, provisional boolean)
language sql stable security definer set search_path = public as $$
  with span as (
    -- Wochen und Monate laufen nach UTC, Woche ab Montag.
    select case p_board when 'week' then w when 'last_week' then w - interval '7 days'
                        when 'month' then m end as a,
           case p_board when 'last_week' then w else 'infinity'::timestamptz end as b
      from (select date_trunc('week', now() at time zone 'utc') at time zone 'utc' as w,
                   date_trunc('month', now() at time zone 'utc') at time zone 'utc' as m) t
  ),
  g as (
    select white_id, black_id, result from games, span
     where p_board in ('week', 'last_week', 'month')
       and status = 'finished' and rated and ended_at >= span.a and ended_at < span.b
       and white_id is distinct from black_id
       and coalesce(array_length(moves, 1), 0) >= 2
  ),
  pts as (
    select white_id as p, case result when '1-0' then 2 when '1/2-1/2' then 1 else 0 end as s from g
    union all
    select black_id, case result when '0-1' then 2 when '1/2-1/2' then 1 else 0 end from g
  ),
  base as (
    select r.player_id as p, round(r.rating)::int as v, r.games as n, 0 as w, 0 as d,
           (r.games < 10 or r.rd > 150) as prov
      from player_ratings r where r.speed = p_board and r.games > 0
    union all
    select pts.p, sum(pts.s)::int, count(*)::int, (count(*) filter (where pts.s = 2))::int,
           (count(*) filter (where pts.s = 1))::int, false
      from pts where pts.p is not null group by pts.p
    union all
    select z.player_id, case p_board when 'rush' then z.rush_best else z.rating end, z.solved, 0, 0, false
      from puzzle_scores z
     where (p_board = 'puzzle' and z.solved > 0) or (p_board = 'rush' and z.rush_best > 0)
  ),
  ranked as (
    select row_number() over (order by b.v desc, b.w desc, b.n desc, pr.created_at, pr.id)::int as pos,
           count(*) over ()::int as cnt, b.*, pr.name, pr.country, pr.avatar, pr.avatar_color,
           pr.rating, pr.games_played
      from base b join profiles pr on pr.id = b.p
     where auth.uid() is not null
       and ((select coalesce(bool_or(s.in_ranking), false) from bot_settings s)
            or not exists (select 1 from bot_players x where x.player_id = b.p))
       and case p_scope
         when 'world' then true
         when 'country' then pr.country = (select me.country from profiles me where me.id = auth.uid())
         when 'friends' then b.p = auth.uid() or exists (
           select 1 from friendships f where f.status = 'accepted'
              and ((f.requester = auth.uid() and f.addressee = b.p)
                or (f.addressee = auth.uid() and f.requester = b.p)))
         when 'clan' then exists (
           select 1 from clan_members c join clan_members mine on mine.clan_id = c.clan_id
            where c.player_id = b.p and mine.player_id = auth.uid())
         else false end
  )
  select r.pos, r.cnt, r.p, r.name, r.country, r.avatar, r.avatar_color, r.rating, r.games_played,
         r.v, r.n, r.w, r.d, r.prov
    from ranked r
   where r.pos <= least(greatest(p_top, 1), 100)
      or abs(r.pos - (select me.pos from ranked me where me.p = auth.uid())) <= 2
   order by r.pos;
$$;

-- Clans nach Punkten ihrer Mitglieder in dieser Woche, dann nach Ø Wertung.
create or replace function public.clan_leaderboard(p_top integer default 50)
returns table (place integer, clan_id uuid, name text, tag text, motto text, color integer,
               open boolean, owner_id uuid, members integer, avg_rating integer,
               points integer, mine boolean)
language sql stable security definer set search_path = public as $$
  with w as (
    select date_trunc('week', now() at time zone 'utc') at time zone 'utc' as a
  ),
  g as (
    select white_id, black_id, result from games, w
     where status = 'finished' and rated and ended_at >= w.a and white_id is distinct from black_id
       and coalesce(array_length(moves, 1), 0) >= 2
  ),
  pts as (
    select x.p, sum(x.s)::int as s from (
      select white_id as p, case result when '1-0' then 2 when '1/2-1/2' then 1 else 0 end as s from g
      union all
      select black_id, case result when '0-1' then 2 when '1/2-1/2' then 1 else 0 end from g) x
     group by x.p
  ),
  c as (
    select m.clan_id as id, count(*)::int as n, round(avg(pr.rating))::int as r,
           coalesce(sum(pts.s), 0)::int as s, bool_or(m.player_id = auth.uid()) as mine
      from clan_members m join profiles pr on pr.id = m.player_id
      left join pts on pts.p = m.player_id
     group by m.clan_id
  ),
  ranked as (
    select row_number() over (order by c.s desc, c.r desc, k.created_at, k.id)::int as pos, c.*,
           k.name, k.tag, k.motto, k.color, k.open, k.owner_id
      from c join clans k on k.id = c.id where auth.uid() is not null
  )
  select r.pos, r.id, r.name, r.tag, r.motto, r.color, r.open, r.owner_id, r.n, r.r, r.s, r.mine
    from ranked r where r.pos <= least(greatest(p_top, 1), 100) or r.mine
   order by r.pos;
$$;

-- Schalter für den Besitzer: Bots in den Ranglisten zeigen?
create or replace function public.admin_ranking_bots()
returns boolean language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'Nur der Besitzer.' using errcode = '42501';
  end if;
  return (select in_ranking from bot_settings where id = 1);
end $$;

create or replace function public.admin_set_ranking_bots(p_show boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'Nur der Besitzer.' using errcode = '42501';
  end if;
  update bot_settings set in_ranking = p_show, updated_at = now() where id = 1;
end $$;

revoke all on function public.admin_ranking_bots(),
  public.admin_set_ranking_bots(boolean) from public, anon;
grant execute on function public.admin_ranking_bots(),
  public.admin_set_ranking_bots(boolean) to authenticated;

revoke all on function public.leaderboard(text, text, integer),
  public.clan_leaderboard(integer) from public, anon;
grant execute on function public.leaderboard(text, text, integer),
  public.clan_leaderboard(integer) to authenticated;

-- Kontrolle: zeigt, ob Bots in den Ranglisten stehen (false = nein).
select in_ranking as bots_in_ranglisten from public.bot_settings;
