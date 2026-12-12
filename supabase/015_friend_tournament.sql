-- ChessVerse – Online, Teil 15: Turnier unter Freunden (jeder gegen jeden).
-- Nach 001 bis 014 einmal im Supabase-SQL-Editor ausführen (Run).
--
-- Ablauf: Jemand legt ein Turnier an (3–8 Plätze), Freunde treten bei,
-- der Gründer startet. Dann steht fest, wer gegen wen spielt (jeder einmal
-- gegen jeden). Jede Paarung spielt man, wann beide Zeit haben: einer tippt
-- „Spielen“, der andere nimmt an. Sieg 2 Punkte, Remis 1. Wird eine Partie
-- ohne Zug abgebrochen, kann man die Paarung neu starten.

create table if not exists public.tournaments (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 3 and 40),
  created_by uuid not null references public.profiles (id) on delete cascade,
  initial_ms integer not null check (initial_ms between 60000 and 3600000),
  increment_ms integer not null default 0 check (increment_ms between 0 and 60000),
  max_players integer not null default 8 check (max_players between 3 and 8),
  status text not null default 'open' check (status in ('open', 'running', 'finished', 'cancelled')),
  created_at timestamptz not null default now(),
  started_at timestamptz,
  ended_at timestamptz
);

create table if not exists public.tournament_players (
  tournament_id uuid not null references public.tournaments (id) on delete cascade,
  player_id uuid not null references public.profiles (id) on delete cascade,
  score integer not null default 0,
  games integer not null default 0,
  wins integer not null default 0,
  joined_at timestamptz not null default now(),
  primary key (tournament_id, player_id)
);

create table if not exists public.tournament_pairings (
  id uuid primary key default gen_random_uuid(),
  tournament_id uuid not null references public.tournaments (id) on delete cascade,
  round integer not null,
  white_id uuid not null references public.profiles (id) on delete cascade,
  black_id uuid not null references public.profiles (id) on delete cascade,
  game_id uuid references public.games (id) on delete set null,
  result text check (result in ('1-0', '0-1', '1/2-1/2')),
  forfeit boolean not null default false
);
create index if not exists tournament_pairings_t on public.tournament_pairings (tournament_id);

alter table public.games add column if not exists tournament_id uuid
  references public.tournaments (id) on delete set null;

alter table public.tournaments enable row level security;
alter table public.tournament_players enable row level security;
alter table public.tournament_pairings enable row level security;
drop policy if exists "turniere lesen" on public.tournaments;
create policy "turniere lesen" on public.tournaments for select to authenticated using (true);
drop policy if exists "turnier spieler lesen" on public.tournament_players;
create policy "turnier spieler lesen" on public.tournament_players for select to authenticated using (true);
drop policy if exists "turnier paarungen lesen" on public.tournament_pairings;
create policy "turnier paarungen lesen" on public.tournament_pairings for select to authenticated using (true);
revoke all on public.tournaments, public.tournament_players, public.tournament_pairings from anon, authenticated;
grant select on public.tournaments, public.tournament_players, public.tournament_pairings to authenticated;

create or replace function public._is_friend(a uuid, b uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from friendships f where f.status = 'accepted'
     and ((f.requester = a and f.addressee = b) or (f.requester = b and f.addressee = a)));
$$;
revoke all on function public._is_friend(uuid, uuid) from public, anon, authenticated;

-- Punkte neu zählen und Turnier beenden, wenn alle Paarungen ein Ergebnis haben.
create or replace function public._tournament_recount(p_t uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  update tournament_players tp set
      score = coalesce(x.score, 0), games = coalesce(x.games, 0), wins = coalesce(x.wins, 0)
    from (select tp2.player_id,
                 sum(case when p.result = '1/2-1/2' then 1
                          when (p.result = '1-0') = (p.white_id = tp2.player_id) then 2 else 0 end)::int as score,
                 count(p.id)::int as games,
                 count(p.id) filter (where p.result <> '1/2-1/2'
                          and (p.result = '1-0') = (p.white_id = tp2.player_id))::int as wins
            from tournament_players tp2
            left join tournament_pairings p on p.tournament_id = tp2.tournament_id
                 and p.result is not null and tp2.player_id in (p.white_id, p.black_id)
           where tp2.tournament_id = p_t
           group by tp2.player_id) x
   where tp.tournament_id = p_t and tp.player_id = x.player_id;
  update tournaments set status = 'finished', ended_at = now()
   where id = p_t and status = 'running'
     and not exists (select 1 from tournament_pairings where tournament_id = p_t and result is null);
end $$;
revoke all on function public._tournament_recount(uuid) from public, anon, authenticated;

-- Partie einer Paarung endet oder wird abgebrochen.
create or replace function public._tournament_game_changed()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.tournament_id is null or new.status = old.status then return new; end if;
  if new.status = 'finished' then
    update tournament_pairings set result = new.result where game_id = new.id and result is null;
    perform _tournament_recount(new.tournament_id);
  elsif new.status = 'aborted' then
    update tournament_pairings set game_id = null where game_id = new.id and result is null;
  end if;
  return new;
end $$;
drop trigger if exists games_tournament on public.games;
create trigger games_tournament after update of status on public.games
  for each row execute function public._tournament_game_changed();

create or replace function public.create_tournament(p_name text, p_initial_ms integer,
    p_increment_ms integer default 0, p_max integer default 8)
returns public.tournaments language plpgsql security definer set search_path = public as $$
declare t public.tournaments; me uuid := auth.uid();
begin
  if me is null then raise exception 'Nicht angemeldet'; end if;
  if (select count(*) from tournaments where created_by = me and status in ('open', 'running')) >= 3 then
    raise exception 'Höchstens 3 laufende Turniere';
  end if;
  insert into tournaments (name, created_by, initial_ms, increment_ms, max_players)
    values (trim(p_name), me, p_initial_ms, p_increment_ms, p_max) returning * into t;
  insert into tournament_players (tournament_id, player_id) values (t.id, me);
  return t;
end $$;

create or replace function public.join_tournament(p_t uuid)
returns void language plpgsql security definer set search_path = public as $$
declare t public.tournaments; me uuid := auth.uid();
begin
  select * into t from tournaments where id = p_t for update;
  if t.id is null or t.status <> 'open' then raise exception 'Turnier ist nicht mehr offen'; end if;
  if not _is_friend(me, t.created_by) then raise exception 'Nur für Freunde des Gründers'; end if;
  if (select count(*) from tournament_players where tournament_id = p_t) >= t.max_players then
    raise exception 'Turnier ist voll';
  end if;
  insert into tournament_players (tournament_id, player_id) values (p_t, me) on conflict do nothing;
end $$;

create or replace function public.leave_tournament(p_t uuid)
returns void language plpgsql security definer set search_path = public as $$
declare t public.tournaments; me uuid := auth.uid();
begin
  select * into t from tournaments where id = p_t;
  if t.id is null or t.status <> 'open' then raise exception 'Nur vor dem Start möglich'; end if;
  if t.created_by = me then raise exception 'Der Gründer kann das Turnier nur absagen'; end if;
  delete from tournament_players where tournament_id = p_t and player_id = me;
end $$;

create or replace function public.cancel_tournament(p_t uuid)
returns void language plpgsql security definer set search_path = public as $$
declare t public.tournaments; me uuid := auth.uid();
begin
  select * into t from tournaments where id = p_t for update;
  if t.id is null or t.created_by <> me then raise exception 'Nur der Gründer'; end if;
  if t.status not in ('open', 'running') then raise exception 'Turnier ist schon vorbei'; end if;
  update tournaments set status = 'cancelled', ended_at = now() where id = p_t;
  update games set status = 'aborted', ended_at = now()
    where tournament_id = p_t and status = 'waiting';
end $$;

-- Start: jeder gegen jeden (Rundensystem, Farben wechseln).
create or replace function public.start_tournament(p_t uuid)
returns void language plpgsql security definer set search_path = public as $$
declare t public.tournaments; me uuid := auth.uid(); ids uuid[]; n integer; r integer; i integer;
        a uuid; b uuid; rest uuid[]; wa integer; wb integer;
begin
  select * into t from tournaments where id = p_t for update;
  if t.id is null or t.created_by <> me then raise exception 'Nur der Gründer'; end if;
  if t.status <> 'open' then raise exception 'Turnier läuft schon'; end if;
  select array_agg(player_id order by joined_at, player_id) into ids
    from tournament_players where tournament_id = p_t;
  n := coalesce(array_length(ids, 1), 0);
  if n < 3 then raise exception 'Mindestens 3 Spieler'; end if;
  if n % 2 = 1 then ids := ids || array[null::uuid]; n := n + 1; end if;
  for r in 0 .. n - 2 loop
    for i in 1 .. n / 2 loop
      a := ids[i]; b := ids[n + 1 - i];
      if a is not null and b is not null then
        -- Weiß bekommt, wer bisher seltener Weiß hatte (bei Gleichstand abwechselnd).
        select count(*) filter (where white_id = a), count(*) filter (where white_id = b)
          into wa, wb from tournament_pairings where tournament_id = p_t;
        if wa < wb or (wa = wb and (r + i) % 2 = 0) then
          insert into tournament_pairings (tournament_id, round, white_id, black_id) values (p_t, r + 1, a, b);
        else
          insert into tournament_pairings (tournament_id, round, white_id, black_id) values (p_t, r + 1, b, a);
        end if;
      end if;
    end loop;
    -- Kreis drehen: erster bleibt, letzter rückt an Platz 2.
    rest := ids[2:n];
    ids := array[ids[1]] || array[rest[n - 1]] || rest[1:n - 2];
  end loop;
  update tournaments set status = 'running', started_at = now() where id = p_t;
end $$;

-- „Spielen“: legt die Partie der Paarung an (Einladung an den Gegner) oder nimmt sie an.
create or replace function public.tournament_play(p_pairing uuid)
returns public.games language plpgsql security definer set search_path = public as $$
declare p public.tournament_pairings; t public.tournaments; g public.games; me uuid := auth.uid();
        opp uuid;
begin
  select * into p from tournament_pairings where id = p_pairing for update;
  if p.id is null or me not in (p.white_id, p.black_id) then raise exception 'Nicht deine Paarung'; end if;
  if p.result is not null then raise exception 'Schon gespielt'; end if;
  select * into t from tournaments where id = p.tournament_id;
  if t.status <> 'running' then raise exception 'Turnier läuft nicht'; end if;
  opp := case when me = p.white_id then p.black_id else p.white_id end;
  if p.game_id is not null then
    select * into g from games where id = p.game_id for update;
    if g.status = 'waiting' and g.created_by <> me then
      update games set white_id = p.white_id, black_id = p.black_id, status = 'active', last_move_at = now()
        where id = g.id returning * into g;
    end if;
    return g;
  end if;
  insert into games (white_id, black_id, invited_id, created_by, initial_ms, increment_ms,
                     white_ms, black_ms, tournament_id)
    values (case when me = p.white_id then me end, case when me = p.black_id then me end,
            opp, me, t.initial_ms, t.increment_ms, t.initial_ms, t.initial_ms, t.id)
    returning * into g;
  update tournament_pairings set game_id = g.id where id = p.id;
  return g;
end $$;

-- Gründer wertet eine Paarung ohne laufende Partie kampflos (z. B. Gegner erscheint nicht).
create or replace function public.tournament_forfeit(p_pairing uuid, p_winner uuid)
returns void language plpgsql security definer set search_path = public as $$
declare p public.tournament_pairings; t public.tournaments; me uuid := auth.uid(); g public.games;
begin
  select * into p from tournament_pairings where id = p_pairing for update;
  if p.id is null then raise exception 'Paarung fehlt'; end if;
  select * into t from tournaments where id = p.tournament_id;
  if t.created_by <> me then raise exception 'Nur der Gründer'; end if;
  if t.status <> 'running' or p.result is not null then raise exception 'Schon entschieden'; end if;
  if p_winner is not null and p_winner not in (p.white_id, p.black_id) then raise exception 'Falscher Spieler'; end if;
  if p.game_id is not null then
    select * into g from games where id = p.game_id;
    if g.status = 'active' then raise exception 'Partie läuft gerade'; end if;
    update games set status = 'aborted', ended_at = now() where id = g.id and status = 'waiting';
  end if;
  update tournament_pairings set forfeit = true, game_id = null,
      result = case when p_winner is null then '1/2-1/2' when p_winner = p.white_id then '1-0' else '0-1' end
    where id = p.id;
  perform _tournament_recount(p.tournament_id);
end $$;

-- Turniere, die mich betreffen: meine eigenen, solche mit mir, und offene/laufende von Freunden.
create or replace function public.friend_tournaments()
returns setof public.tournaments language sql stable security definer set search_path = public as $$
  select t.* from tournaments t
   where (t.created_by = auth.uid()
          or exists (select 1 from tournament_players tp where tp.tournament_id = t.id and tp.player_id = auth.uid())
          or (t.status in ('open', 'running') and _is_friend(auth.uid(), t.created_by)))
     and (t.status in ('open', 'running') or t.ended_at > now() - interval '14 days')
   order by case t.status when 'running' then 0 when 'open' then 1 else 2 end, t.created_at desc
   limit 50;
$$;

grant execute on function public.create_tournament(text, integer, integer, integer),
  public.join_tournament(uuid), public.leave_tournament(uuid), public.cancel_tournament(uuid),
  public.start_tournament(uuid), public.tournament_play(uuid), public.tournament_forfeit(uuid, uuid),
  public.friend_tournaments() to authenticated;
revoke execute on function public.create_tournament(text, integer, integer, integer),
  public.join_tournament(uuid), public.leave_tournament(uuid), public.cancel_tournament(uuid),
  public.start_tournament(uuid), public.tournament_play(uuid), public.tournament_forfeit(uuid, uuid),
  public.friend_tournaments() from anon, public;

do $$ begin
  alter publication supabase_realtime add table public.tournament_pairings;
exception when others then null; end $$;
