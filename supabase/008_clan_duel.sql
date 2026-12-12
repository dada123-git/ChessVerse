-- ChessVerse – Online, Teil 8: Clan-Duelle.
-- Nach 001 bis 007 einmal im Supabase-SQL-Editor ausführen (Run).
--
-- Ein Clan-Duell ist eine Arena mit zwei Clans. Anführer oder Offiziere
-- fordern einen anderen Clan heraus; dessen Anführer/Offiziere nehmen an.
-- Gepaart wird nur Clan gegen Clan. Clan-Punkte = Summe der Arena-Punkte
-- seiner Mitglieder (Sieg 2, Remis 1, Serie doppelt).

alter table public.arenas add column if not exists clan_a uuid references public.clans (id) on delete cascade;
alter table public.arenas add column if not exists clan_b uuid references public.clans (id) on delete cascade;
alter table public.arenas add column if not exists duel_status text
  check (duel_status in ('pending', 'accepted', 'declined'));
alter table public.arena_players add column if not exists clan_id uuid references public.clans (id) on delete set null;
create index if not exists arenas_clan_a on public.arenas (clan_a) where clan_a is not null;
create index if not exists arenas_clan_b on public.arenas (clan_b) where clan_b is not null;

-- Clan und Rolle des Aufrufers.
create or replace function public._my_clan_role(out clan uuid, out role text)
language sql stable security definer set search_path = public as $$
  select clan_id, role from clan_members where player_id = auth.uid();
$$;
revoke execute on function public._my_clan_role() from public, anon, authenticated;

-- Wie in 005, Clan-Duelle zählen nicht als eigene Arenen.
create or replace function public.create_arena(p_name text, p_initial_ms integer,
    p_increment_ms integer, p_minutes integer, p_start_in_minutes integer default 2)
returns public.arenas language plpgsql security definer set search_path = public as $$
declare a public.arenas; me uuid := auth.uid();
begin
  if me is null then raise exception 'Nicht angemeldet'; end if;
  if p_minutes not between 10 and 60 then raise exception 'Dauer 10 bis 60 Minuten'; end if;
  if p_start_in_minutes not between 0 and 1440 then raise exception 'Start höchstens in 24 Stunden'; end if;
  if (select count(*) from arenas where created_by = me and clan_a is null and ends_at > now()) >= 2 then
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

-- Herausforderung an einen anderen Clan. Gilt 24 Stunden.
create or replace function public.create_clan_duel(p_other uuid, p_initial_ms integer,
    p_increment_ms integer, p_minutes integer)
returns public.arenas language plpgsql security definer set search_path = public as $$
declare a public.arenas; me uuid := auth.uid(); mine record; ta text; tb text;
begin
  select * into mine from public._my_clan_role();
  if mine.clan is null then raise exception 'Du bist in keinem Clan'; end if;
  if mine.role not in ('leader', 'officer') then
    raise exception 'Nur Anführer und Offiziere können Duelle starten';
  end if;
  if p_other = mine.clan then raise exception 'Nicht gegen den eigenen Clan'; end if;
  select tag into tb from clans where id = p_other;
  if tb is null then raise exception 'Clan nicht gefunden'; end if;
  select tag into ta from clans where id = mine.clan;
  if p_minutes not between 10 and 60 then raise exception 'Dauer 10 bis 60 Minuten'; end if;
  if exists (select 1 from arenas
              where ((clan_a = mine.clan and clan_b = p_other) or (clan_a = p_other and clan_b = mine.clan))
                and ((duel_status = 'pending' and created_at > now() - interval '24 hours')
                     or (duel_status = 'accepted' and ends_at > now()))) then
    raise exception 'Zwischen euren Clans läuft schon ein Duell';
  end if;
  if (select count(*) from arenas where clan_a = mine.clan and duel_status = 'pending'
        and created_at > now() - interval '24 hours') >= 3 then
    raise exception 'Höchstens drei offene Herausforderungen';
  end if;
  -- Start/Ende vorläufig (wird beim Annehmen neu gesetzt).
  insert into arenas (name, created_by, initial_ms, increment_ms, starts_at, ends_at,
                      clan_a, clan_b, duel_status)
    values ('Clan-Duell ' || ta || ' – ' || tb, me, p_initial_ms, p_increment_ms,
            now() + interval '1 day', now() + interval '1 day' + make_interval(mins => p_minutes),
            mine.clan, p_other, 'pending')
    returning * into a;
  return a;
end $$;

-- Annehmen (Start in 2 Minuten) oder ablehnen.
create or replace function public.answer_clan_duel(p_arena uuid, p_accept boolean)
returns public.arenas language plpgsql security definer set search_path = public as $$
declare a public.arenas; mine record; len interval;
begin
  select * into mine from public._my_clan_role();
  select * into a from arenas where id = p_arena for update;
  if a.id is null or a.clan_b is null then raise exception 'Duell nicht gefunden'; end if;
  if mine.clan is distinct from a.clan_b or mine.role not in ('leader', 'officer') then
    raise exception 'Nur Anführer und Offiziere des herausgeforderten Clans';
  end if;
  if a.duel_status <> 'pending' or a.created_at <= now() - interval '24 hours' then
    raise exception 'Herausforderung nicht mehr offen';
  end if;
  len := a.ends_at - a.starts_at;
  if p_accept then
    update arenas set duel_status = 'accepted',
        starts_at = now() + interval '2 minutes', ends_at = now() + interval '2 minutes' + len
      where id = p_arena returning * into a;
  else
    update arenas set duel_status = 'declined',
        starts_at = now() - interval '1 second', ends_at = now()
      where id = p_arena returning * into a;
  end if;
  return a;
end $$;

-- Beitreten: bei Clan-Duellen nur Mitglieder der beiden Clans (Clan wird gemerkt).
create or replace function public.join_arena(p_arena uuid)
returns void language plpgsql security definer set search_path = public as $$
declare a public.arenas; me uuid := auth.uid(); mine record;
begin
  select * into a from arenas where id = p_arena;
  if a.id is null or a.ends_at <= now() then raise exception 'Arena ist vorbei'; end if;
  if a.clan_a is not null then
    if a.duel_status is distinct from 'accepted' then
      raise exception 'Das Clan-Duell wurde noch nicht angenommen';
    end if;
    select * into mine from public._my_clan_role();
    if mine.clan is null or mine.clan not in (a.clan_a, a.clan_b) then
      raise exception 'Nur für Mitglieder der beiden Clans';
    end if;
    insert into arena_players (arena_id, player_id, clan_id) values (p_arena, me, mine.clan)
      on conflict do nothing;
  else
    insert into arena_players (arena_id, player_id) values (p_arena, me) on conflict do nothing;
  end if;
end $$;

-- Paarung wie in 005, bei Clan-Duellen nur Clan gegen Clan.
create or replace function public.arena_pair(p_arena uuid)
returns public.games language plpgsql security definer set search_path = public as $$
declare a public.arenas; me uuid := auth.uid(); g public.games; other uuid; white boolean;
        my_clan uuid;
begin
  select * into a from arenas where id = p_arena;
  if a.id is null then raise exception 'Arena nicht gefunden'; end if;
  -- Eigene Zeile sperren: so kann mich niemand gleichzeitig in eine zweite Partie holen.
  select clan_id into my_clan from arena_players where arena_id = p_arena and player_id = me for update;
  if not found then raise exception 'Du spielst in dieser Arena nicht mit'; end if;
  if a.clan_a is not null and a.duel_status is distinct from 'accepted' then
    raise exception 'Das Clan-Duell wurde noch nicht angenommen';
  end if;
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
      -- Clan-Duell: nur gegen Mitglieder des anderen Clans.
      and (a.clan_a is null or ap.clan_id is distinct from my_clan)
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

grant execute on function public.create_clan_duel(uuid, integer, integer, integer),
  public.answer_clan_duel(uuid, boolean) to authenticated;
revoke execute on function public.create_clan_duel(uuid, integer, integer, integer),
  public.answer_clan_duel(uuid, boolean) from anon, public;
