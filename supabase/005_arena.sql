-- ChessVerse – Online, Teil 5: Arena-Turniere.
-- Nach 001 bis 004 einmal im Supabase-SQL-Editor ausführen (Run).
--
-- Arena: feste Laufzeit (10–60 Minuten). Wer mitmacht, bekommt nach jeder
-- Partie sofort den nächsten freien Gegner. Punkte: Sieg 2, Remis 1,
-- nach zwei Siegen in Folge doppelt (Serie). Gewertet wird wie sonst auch.

create table if not exists public.arenas (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 3 and 40),
  created_by uuid not null references public.profiles (id) on delete cascade,
  initial_ms integer not null check (initial_ms between 60000 and 900000),
  increment_ms integer not null default 0 check (increment_ms between 0 and 10000),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  created_at timestamptz not null default now(),
  check (ends_at > starts_at)
);
create index if not exists arenas_ends on public.arenas (ends_at);

create table if not exists public.arena_players (
  arena_id uuid not null references public.arenas (id) on delete cascade,
  player_id uuid not null references public.profiles (id) on delete cascade,
  score integer not null default 0,
  games integer not null default 0,
  wins integer not null default 0,
  streak integer not null default 0,
  searching_since timestamptz,
  joined_at timestamptz not null default now(),
  primary key (arena_id, player_id)
);

alter table public.games add column if not exists arena_id uuid references public.arenas (id) on delete set null;

alter table public.arenas enable row level security;
alter table public.arena_players enable row level security;
drop policy if exists "arenen lesen" on public.arenas;
create policy "arenen lesen" on public.arenas for select to authenticated using (true);
drop policy if exists "arena-spieler lesen" on public.arena_players;
create policy "arena-spieler lesen" on public.arena_players for select to authenticated using (true);
revoke all on public.arenas, public.arena_players from anon, authenticated;
grant select on public.arenas, public.arena_players to authenticated;

-- Arena anlegen. Höchstens 2 offene Arenen pro Person.
create or replace function public.create_arena(p_name text, p_initial_ms integer,
    p_increment_ms integer, p_minutes integer, p_start_in_minutes integer default 2)
returns public.arenas language plpgsql security definer set search_path = public as $$
declare a public.arenas; me uuid := auth.uid();
begin
  if me is null then raise exception 'Nicht angemeldet'; end if;
  if p_minutes not between 10 and 60 then raise exception 'Dauer 10 bis 60 Minuten'; end if;
  if p_start_in_minutes not between 0 and 1440 then raise exception 'Start höchstens in 24 Stunden'; end if;
  if (select count(*) from arenas where created_by = me and ends_at > now()) >= 2 then
    raise exception 'Du hast schon zwei offene Arenen';
  end if;
  insert into arenas (name, created_by, initial_ms, increment_ms, starts_at, ends_at)
    values (trim(p_name), me, p_initial_ms, p_increment_ms,
            now() + make_interval(mins => p_start_in_minutes),
            now() + make_interval(mins => p_start_in_minutes + p_minutes))
    returning * into a;
  insert into arena_players (arena_id, player_id) values (a.id, me);
  return a;
end $$;

create or replace function public.join_arena(p_arena uuid)
returns void language plpgsql security definer set search_path = public as $$
declare a public.arenas; me uuid := auth.uid();
begin
  select * into a from arenas where id = p_arena;
  if a.id is null or a.ends_at <= now() then raise exception 'Arena ist vorbei'; end if;
  insert into arena_players (arena_id, player_id) values (p_arena, me) on conflict do nothing;
end $$;

-- Pause / aussteigen: Punkte bleiben, es wird nur nicht mehr gesucht.
create or replace function public.leave_arena(p_arena uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  update arena_players set searching_since = null
    where arena_id = p_arena and player_id = auth.uid();
end $$;

-- Nächsten Gegner suchen. Gibt die neue (oder laufende) Partie zurück,
-- sonst null (dann wartet man und fragt in ein paar Sekunden wieder).
create or replace function public.arena_pair(p_arena uuid)
returns public.games language plpgsql security definer set search_path = public as $$
declare a public.arenas; me uuid := auth.uid(); g public.games; other uuid; white boolean;
begin
  select * into a from arenas where id = p_arena;
  if a.id is null then raise exception 'Arena nicht gefunden'; end if;
  -- Eigene Zeile sperren: so kann mich niemand gleichzeitig in eine zweite Partie holen.
  perform 1 from arena_players where arena_id = p_arena and player_id = me for update;
  if not found then raise exception 'Du spielst in dieser Arena nicht mit'; end if;
  -- Läuft schon eine Partie? Dann diese.
  select * into g from games
    where arena_id = p_arena and status = 'active' and me in (white_id, black_id)
    order by created_at desc limit 1;
  if g.id is not null then return g; end if;
  if now() < a.starts_at or now() >= a.ends_at then
    update arena_players set searching_since = null where arena_id = p_arena and player_id = me;
    return null;
  end if;
  -- Wartenden Gegner nehmen (nicht den letzten Gegner, wenn es andere gibt).
  select ap.player_id into other from arena_players ap
    where ap.arena_id = p_arena and ap.player_id <> me and ap.searching_since is not null
      and ap.searching_since > now() - interval '30 seconds'
    order by (ap.player_id = (select case when gg.white_id = me then gg.black_id else gg.white_id end
                                from games gg where gg.arena_id = p_arena and me in (gg.white_id, gg.black_id)
                                order by gg.created_at desc limit 1)) nulls first,
             ap.searching_since
    limit 1
    for update skip locked;
  if other is null then
    update arena_players set searching_since = now() where arena_id = p_arena and player_id = me;
    return null;
  end if;
  white := random() < 0.5;
  insert into games (white_id, black_id, created_by, initial_ms, increment_ms,
                     white_ms, black_ms, status, last_move_at, arena_id)
    values (case when white then me else other end, case when white then other else me end,
            me, a.initial_ms, a.increment_ms, a.initial_ms, a.initial_ms, 'active', now(), p_arena)
    returning * into g;
  update arena_players set searching_since = null
    where arena_id = p_arena and player_id in (me, other);
  return g;
end $$;

-- _finish neu: wie in 001, dazu Arena-Punkte.
create or replace function public._finish(p_game uuid, p_result text, p_reason text)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; rw integer; rb integer; ew float; sw float; k integer := 32;
        a public.arenas; p uuid; s float;
begin
  update games set status = 'finished', result = p_result, reason = p_reason, ended_at = now(),
                   draw_offer = null
    where id = p_game and status = 'active' returning * into g;
  if g.id is null then raise exception 'Partie läuft nicht'; end if;
  if g.rated and g.white_id is not null and g.black_id is not null
     and coalesce(array_length(g.moves, 1), 0) >= 2 then
    select rating into rw from profiles where id = g.white_id;
    select rating into rb from profiles where id = g.black_id;
    ew := 1.0 / (1 + power(10, (rb - rw) / 400.0));
    sw := case p_result when '1-0' then 1 when '0-1' then 0 else 0.5 end;
    update profiles set rating = greatest(100, rw + round(k * (sw - ew))::int),
        games_played = games_played + 1 where id = g.white_id;
    update profiles set rating = greatest(100, rb + round(k * ((1 - sw) - (1 - ew)))::int),
        games_played = games_played + 1 where id = g.black_id;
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

revoke all on function public.create_arena(text, integer, integer, integer, integer),
  public.join_arena(uuid), public.leave_arena(uuid), public.arena_pair(uuid) from public, anon;
grant execute on function public.create_arena(text, integer, integer, integer, integer),
  public.join_arena(uuid), public.leave_arena(uuid), public.arena_pair(uuid) to authenticated;

do $$ begin
  alter publication supabase_realtime add table public.arena_players;
exception when others then null; end $$;
