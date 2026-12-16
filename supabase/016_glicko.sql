-- ChessVerse 016: Glicko-Wertung je Bedenkzeit (Bullet, Blitz, Rapid).
-- Braucht 001–015. Einfach komplett im SQL-Editor ausführen.
--
-- - Jede Spielerin hat drei unabhängige Wertungen (Start 1200 ± 350).
-- - Kategorie aus der Bedenkzeit: Grundzeit + 40 × Inkrement
--   unter 3 Minuten = Bullet, unter 10 Minuten = Blitz, sonst Rapid
--   (Fernschach zählt als Rapid).
-- - Glicko-1 wie in der App (lib/features/rating/glicko.dart):
--   kleinste Unsicherheit 45, Inaktivität c = 11 pro Tag, höchstens 350.
-- - profiles.rating bleibt für Ranglisten und Spielersuche und bekommt die
--   Wertung der zuletzt gespielten Kategorie.
-- - Gewertet wird nur einmal pro Partie (_finish läuft nur bei status 'active').

create table if not exists public.player_ratings (
  player_id uuid not null references public.profiles (id) on delete cascade,
  speed text not null check (speed in ('bullet', 'blitz', 'rapid')),
  rating double precision not null default 1200,
  rd double precision not null default 350,
  games integer not null default 0,
  peak integer,
  last_played timestamptz,
  primary key (player_id, speed)
);

alter table public.player_ratings enable row level security;
drop policy if exists "wertungen lesen" on public.player_ratings;
create policy "wertungen lesen" on public.player_ratings
  for select to authenticated using (true);
grant select on public.player_ratings to authenticated;

alter table public.games add column if not exists speed text;
alter table public.games add column if not exists white_rd real;
alter table public.games add column if not exists black_rd real;

create or replace function public._game_speed(p_initial_ms integer, p_increment_ms integer)
returns text language sql immutable as $$
  select case
    when p_initial_ms::bigint + 40 * p_increment_ms::bigint < 180000 then 'bullet'
    when p_initial_ms::bigint + 40 * p_increment_ms::bigint < 600000 then 'blitz'
    else 'rapid' end
$$;

-- Glicko-1: neue Wertung und Unsicherheit nach einer Partie.
create or replace function public._glicko(r float8, rd float8, ro float8, rdo float8, s float8,
                                          out nr float8, out nrd float8)
language plpgsql immutable as $$
declare q float8 := ln(10) / 400; g float8; e float8; d2 float8; den float8;
begin
  g := 1 / sqrt(1 + 3 * q * q * rdo * rdo / (pi() * pi()));
  e := 1 / (1 + power(10, -g * (r - ro) / 400));
  d2 := 1 / (q * q * g * g * e * (1 - e));
  den := 1 / (rd * rd) + 1 / d2;
  nr := r + q / den * g * (s - e);
  nrd := greatest(45, sqrt(1 / den));
end $$;

-- Unsicherheit heute (wächst ohne Partien).
create or replace function public._glicko_rd_now(rd float8, last timestamptz)
returns float8 language sql stable as $$
  select case when last is null then rd
    else least(350, sqrt(rd * rd + 121 * greatest(0, extract(epoch from now() - last) / 86400.0)))
  end
$$;

-- _finish wie in 012, Wertung jetzt nach Glicko je Kategorie.
create or replace function public._finish(p_game uuid, p_result text, p_reason text)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; sw float8; a public.arenas; p uuid; s float;
        sp text; pw public.player_ratings; pb public.player_ratings;
        rdw float8; rdb float8; w record; b record; ow integer; ob integer;
begin
  update games set status = 'finished', result = p_result, reason = p_reason, ended_at = now(),
                   draw_offer = null
    where id = p_game and status = 'active' returning * into g;
  if g.id is null then raise exception 'Partie läuft nicht'; end if;
  if g.rated and g.white_id is not null and g.black_id is not null
     and g.white_id <> g.black_id
     and coalesce(array_length(g.moves, 1), 0) >= 2 then
    sp := _game_speed(g.initial_ms, g.increment_ms);
    insert into player_ratings (player_id, speed) values (g.white_id, sp), (g.black_id, sp)
      on conflict do nothing;
    select * into pw from player_ratings where player_id = g.white_id and speed = sp for update;
    select * into pb from player_ratings where player_id = g.black_id and speed = sp for update;
    rdw := _glicko_rd_now(pw.rd, pw.last_played);
    rdb := _glicko_rd_now(pb.rd, pb.last_played);
    sw := case p_result when '1-0' then 1 when '0-1' then 0 else 0.5 end;
    select * into w from _glicko(pw.rating, rdw, pb.rating, rdb, sw);
    select * into b from _glicko(pb.rating, rdb, pw.rating, rdw, 1 - sw);
    update player_ratings set rating = w.nr, rd = w.nrd, games = games + 1, last_played = now(),
        peak = case when games + 1 >= 10 and w.nrd <= 150
                    then greatest(coalesce(peak, 0), round(w.nr)::int) else peak end
      where player_id = g.white_id and speed = sp;
    update player_ratings set rating = b.nr, rd = b.nrd, games = games + 1, last_played = now(),
        peak = case when games + 1 >= 10 and b.nrd <= 150
                    then greatest(coalesce(peak, 0), round(b.nr)::int) else peak end
      where player_id = g.black_id and speed = sp;
    ow := round(pw.rating)::int;
    ob := round(pb.rating)::int;
    update profiles set rating = round(w.nr)::int, games_played = games_played + 1 where id = g.white_id;
    update profiles set rating = round(b.nr)::int, games_played = games_played + 1 where id = g.black_id;
    update games set speed = sp,
                     white_rating = round(w.nr)::int, black_rating = round(b.nr)::int,
                     white_change = round(w.nr)::int - ow, black_change = round(b.nr)::int - ob,
                     white_rd = w.nrd, black_rd = b.nrd
      where id = g.id returning * into g;
  end if;
  -- Arena-Punkte (nur Partien, die vor dem Ende begonnen haben und mindestens 2 Züge hatten).
  if g.arena_id is not null and coalesce(array_length(g.moves, 1), 0) >= 2 then
    select * into a from arenas where id = g.arena_id;
    if a.id is not null and g.created_at < a.ends_at then
      foreach p in array array[g.white_id, g.black_id] loop
        s := case when p_result = '1/2-1/2' then 0.5
                  when (p_result = '1-0') = (p = g.white_id) then 1 else 0 end;
        update arena_players set
            games = games + 1,
            wins = wins + (s = 1)::int,
            score = score + (case when s = 1 then 2 when s = 0.5 then 1 else 0 end)
                          * (case when streak >= 2 then 2 else 1 end),
            streak = case when s = 1 then streak + 1 else 0 end
          where arena_id = g.arena_id and player_id = p;
      end loop;
    end if;
  end if;
  return g;
end $$;
revoke all on function public._finish(uuid, text, text) from public, anon, authenticated;
revoke all on function public._glicko(float8, float8, float8, float8, float8) from public, anon, authenticated;
