-- ChessVerse Online – Grundgerüst (Alpha 0.20)
-- Einmal komplett im Supabase SQL-Editor ausführen („Run“).
-- Enthält: Profile, Rangliste, Freunde, Clans, Online-Partien.
-- Schreibzugriffe auf Partien und Wertung NUR über Funktionen (kein Schummeln
-- per direktem Ändern der Tabelle).

-- ---------------------------------------------------------------- Profile
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  name text not null default 'Spieler' check (char_length(name) between 1 and 24),
  country text check (country is null or country ~ '^[A-Z]{2}$'),
  avatar_color integer,
  rating integer not null default 1200,
  games_played integer not null default 0,
  friend_code text not null unique
    default upper(substr(md5(gen_random_uuid()::text), 1, 8)),
  created_at timestamptz not null default now(),
  last_seen timestamptz not null default now()
);

-- Neues Konto -> Profil automatisch anlegen.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id) values (new.id) on conflict do nothing;
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

alter table public.profiles enable row level security;
drop policy if exists "profiles lesen" on public.profiles;
create policy "profiles lesen" on public.profiles
  for select to authenticated using (true);
drop policy if exists "eigenes profil aendern" on public.profiles;
create policy "eigenes profil aendern" on public.profiles
  for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
-- Wertung und Partienzahl kann man NICHT selbst ändern.
grant update (name, country, avatar_color, last_seen) on public.profiles to authenticated;

-- ---------------------------------------------------------------- Freunde
create table if not exists public.friendships (
  id uuid primary key default gen_random_uuid(),
  requester uuid not null references public.profiles (id) on delete cascade,
  addressee uuid not null references public.profiles (id) on delete cascade,
  status text not null default 'pending' check (status in ('pending', 'accepted')),
  created_at timestamptz not null default now(),
  check (requester <> addressee)
);
create unique index if not exists friendships_pair
  on public.friendships (least(requester, addressee), greatest(requester, addressee));

alter table public.friendships enable row level security;
drop policy if exists "freunde lesen" on public.friendships;
create policy "freunde lesen" on public.friendships
  for select to authenticated using (auth.uid() in (requester, addressee));
drop policy if exists "anfrage senden" on public.friendships;
create policy "anfrage senden" on public.friendships
  for insert to authenticated with check (requester = auth.uid() and status = 'pending');
drop policy if exists "anfrage annehmen" on public.friendships;
create policy "anfrage annehmen" on public.friendships
  for update to authenticated using (addressee = auth.uid()) with check (addressee = auth.uid());
drop policy if exists "freundschaft beenden" on public.friendships;
create policy "freundschaft beenden" on public.friendships
  for delete to authenticated using (auth.uid() in (requester, addressee));

revoke all on public.friendships from anon, authenticated;
grant select, insert, delete on public.friendships to authenticated;
grant update (status) on public.friendships to authenticated;

-- ---------------------------------------------------------------- Clans
create table if not exists public.clans (
  id uuid primary key default gen_random_uuid(),
  name text not null unique check (char_length(name) between 3 and 30),
  tag text not null unique check (tag ~ '^[A-Z0-9]{2,5}$'),
  motto text not null default '' check (char_length(motto) <= 80),
  color integer,
  open boolean not null default true,
  owner_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.clan_members (
  player_id uuid primary key references public.profiles (id) on delete cascade,
  clan_id uuid not null references public.clans (id) on delete cascade,
  role text not null default 'member' check (role in ('leader', 'officer', 'member')),
  joined_at timestamptz not null default now()
);

alter table public.clans enable row level security;
alter table public.clan_members enable row level security;

drop policy if exists "clans lesen" on public.clans;
create policy "clans lesen" on public.clans for select to authenticated using (true);
drop policy if exists "clan aendern" on public.clans;
create policy "clan aendern" on public.clans
  for update to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "clan aufloesen" on public.clans;
create policy "clan aufloesen" on public.clans
  for delete to authenticated using (owner_id = auth.uid());

drop policy if exists "mitglieder lesen" on public.clan_members;
create policy "mitglieder lesen" on public.clan_members for select to authenticated using (true);
drop policy if exists "clan verlassen" on public.clan_members;
create policy "clan verlassen" on public.clan_members
  for delete to authenticated using (
    player_id = auth.uid()
    or exists (select 1 from public.clans c where c.id = clan_id and c.owner_id = auth.uid()));

revoke all on public.clans, public.clan_members from anon, authenticated;
grant select, delete on public.clans, public.clan_members to authenticated;
grant update (motto, color, open) on public.clans to authenticated;

-- Clan gründen (Gründer wird Anführer).
create or replace function public.create_clan(p_name text, p_tag text, p_motto text default '',
    p_color integer default null, p_open boolean default true)
returns public.clans language plpgsql security definer set search_path = public as $$
declare c public.clans;
begin
  if auth.uid() is null then raise exception 'nicht angemeldet'; end if;
  if exists (select 1 from clan_members where player_id = auth.uid()) then
    raise exception 'Du bist schon in einem Clan';
  end if;
  insert into clans (name, tag, motto, color, open, owner_id)
    values (trim(p_name), upper(trim(p_tag)), coalesce(p_motto, ''), p_color, p_open, auth.uid())
    returning * into c;
  insert into clan_members (player_id, clan_id, role) values (auth.uid(), c.id, 'leader');
  return c;
end $$;

-- Offenem Clan beitreten.
create or replace function public.join_clan(p_clan uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'nicht angemeldet'; end if;
  if not exists (select 1 from clans where id = p_clan and open) then
    raise exception 'Clan nicht gefunden oder geschlossen';
  end if;
  if (select count(*) from clan_members where clan_id = p_clan) >= 50 then
    raise exception 'Clan ist voll';
  end if;
  insert into clan_members (player_id, clan_id) values (auth.uid(), p_clan);
end $$;

-- ---------------------------------------------------------------- Partien
create table if not exists public.games (
  id uuid primary key default gen_random_uuid(),
  white_id uuid references public.profiles (id) on delete set null,
  black_id uuid references public.profiles (id) on delete set null,
  invited_id uuid references public.profiles (id) on delete set null,
  created_by uuid not null references public.profiles (id) on delete cascade,
  initial_ms integer not null check (initial_ms between 60000 and 3600000),
  increment_ms integer not null default 0 check (increment_ms between 0 and 60000),
  moves text[] not null default '{}',
  white_ms integer not null,
  black_ms integer not null,
  status text not null default 'waiting'
    check (status in ('waiting', 'active', 'finished', 'aborted')),
  result text check (result in ('1-0', '0-1', '1/2-1/2')),
  reason text,
  rated boolean not null default true,
  last_move_at timestamptz,
  created_at timestamptz not null default now(),
  ended_at timestamptz
);
create index if not exists games_waiting on public.games (status) where status = 'waiting';

alter table public.games enable row level security;
drop policy if exists "partien lesen" on public.games;
create policy "partien lesen" on public.games for select to authenticated using (
  auth.uid() in (white_id, black_id, invited_id, created_by)
  or (status = 'waiting' and invited_id is null)
  or status = 'finished');

revoke all on public.games from anon, authenticated;
grant select on public.games to authenticated;

-- Herausforderung erstellen (offen für alle oder an einen Freund).
create or replace function public.create_game(p_color text, p_initial_ms integer,
    p_increment_ms integer default 0, p_invited uuid default null)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid(); white boolean;
begin
  if me is null then raise exception 'nicht angemeldet'; end if;
  white := case p_color when 'white' then true when 'black' then false else random() < 0.5 end;
  -- Alte offene Herausforderungen von mir aufräumen.
  update games set status = 'aborted', ended_at = now()
    where created_by = me and status = 'waiting';
  insert into games (white_id, black_id, invited_id, created_by, initial_ms, increment_ms,
                     white_ms, black_ms)
    values (case when white then me end, case when white then null else me end,
            p_invited, me, p_initial_ms, p_increment_ms, p_initial_ms, p_initial_ms)
    returning * into g;
  return g;
end $$;

-- Herausforderung annehmen.
create or replace function public.join_game(p_game uuid)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid();
begin
  select * into g from games where id = p_game for update;
  if g.id is null or g.status <> 'waiting' then raise exception 'Partie nicht mehr offen'; end if;
  if g.created_by = me then raise exception 'Eigene Herausforderung'; end if;
  if g.invited_id is not null and g.invited_id <> me then raise exception 'Nicht eingeladen'; end if;
  update games set
      white_id = coalesce(white_id, me),
      black_id = coalesce(black_id, me),
      status = 'active',
      last_move_at = now()
    where id = p_game returning * into g;
  return g;
end $$;

-- Interne Hilfe: Partie beenden und Wertung (Elo, K = 32) anpassen.
create or replace function public._finish(p_game uuid, p_result text, p_reason text)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; rw integer; rb integer; ew float; sw float; k integer := 32;
begin
  update games set status = 'finished', result = p_result, reason = p_reason, ended_at = now()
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
  return g;
end $$;
revoke all on function public._finish(uuid, text, text) from public, anon, authenticated;

-- Zug spielen. Prüft: am Zug, richtige Zugnummer, Uhr. (Regelprüfung macht
-- vorerst die App; Server-Prüfung kommt später.)
create or replace function public.play_move(p_game uuid, p_uci text, p_ply integer,
    p_end_result text default null, p_end_reason text default null)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid(); n integer; white_to_move boolean;
        spent integer; left_ms integer;
begin
  if p_uci !~ '^[a-h][1-8][a-h][1-8][qrbn]?$' then raise exception 'Ungültiger Zug'; end if;
  select * into g from games where id = p_game for update;
  if g.id is null or g.status <> 'active' then raise exception 'Partie läuft nicht'; end if;
  n := coalesce(array_length(g.moves, 1), 0);
  if p_ply <> n + 1 then raise exception 'Falsche Zugnummer'; end if;
  white_to_move := n % 2 = 0;
  if (white_to_move and me is distinct from g.white_id)
     or (not white_to_move and me is distinct from g.black_id) then
    raise exception 'Nicht am Zug';
  end if;
  -- Erster Zug je Seite kostet keine Zeit.
  spent := case when n < 2 then 0
                else (extract(epoch from (now() - g.last_move_at)) * 1000)::int end;
  left_ms := (case when white_to_move then g.white_ms else g.black_ms end) - spent;
  if left_ms <= 0 then
    update games set white_ms = case when white_to_move then 0 else white_ms end,
                     black_ms = case when white_to_move then black_ms else 0 end
      where id = p_game;
    return public._finish(p_game, case when white_to_move then '0-1' else '1-0' end, 'timeout');
  end if;
  update games set
      moves = moves || p_uci,
      white_ms = case when white_to_move then left_ms + increment_ms else white_ms end,
      black_ms = case when white_to_move then black_ms else left_ms + increment_ms end,
      last_move_at = now()
    where id = p_game returning * into g;
  -- Matt/Patt usw. meldet die App direkt mit dem letzten Zug.
  if p_end_result is not null then
    return public._finish(p_game, p_end_result, coalesce(p_end_reason, 'checkmate'));
  end if;
  return g;
end $$;

-- Aufgeben.
create or replace function public.resign_game(p_game uuid)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid();
begin
  select * into g from games where id = p_game;
  if me is distinct from g.white_id and me is distinct from g.black_id then
    raise exception 'Nicht deine Partie';
  end if;
  return public._finish(p_game, case when me = g.white_id then '0-1' else '1-0' end, 'resign');
end $$;

-- Zeit des Gegners abgelaufen? Dann gewinnt, wer fragt.
create or replace function public.claim_timeout(p_game uuid)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid(); n integer; white_to_move boolean; left_ms integer;
begin
  select * into g from games where id = p_game;
  if g.status <> 'active' then return g; end if;
  if me is distinct from g.white_id and me is distinct from g.black_id then
    raise exception 'Nicht deine Partie';
  end if;
  n := coalesce(array_length(g.moves, 1), 0);
  white_to_move := n % 2 = 0;
  if (white_to_move and me = g.white_id) or (not white_to_move and me = g.black_id) then
    raise exception 'Du bist selbst am Zug';
  end if;
  left_ms := (case when white_to_move then g.white_ms else g.black_ms end)
             - (extract(epoch from (now() - g.last_move_at)) * 1000)::int;
  -- Ohne einen einzigen Zug: nach 60 s ohne Wertung abbrechen.
  if n < 2 then
    if now() - g.last_move_at > interval '60 seconds' then
      update games set status = 'aborted', reason = 'no_start', ended_at = now()
        where id = p_game returning * into g;
    end if;
    return g;
  end if;
  if left_ms > 0 then return g; end if;
  return public._finish(p_game, case when white_to_move then '0-1' else '1-0' end, 'timeout');
end $$;

-- Offene Herausforderung zurückziehen.
create or replace function public.cancel_game(p_game uuid)
returns void language sql security definer set search_path = public as $$
  update games set status = 'aborted', ended_at = now()
   where id = p_game and status = 'waiting' and created_by = auth.uid();
$$;

grant execute on function public.create_clan(text, text, text, integer, boolean),
  public.join_clan(uuid), public.create_game(text, integer, integer, uuid),
  public.join_game(uuid), public.play_move(uuid, text, integer, text, text),
  public.resign_game(uuid), public.claim_timeout(uuid), public.cancel_game(uuid)
  to authenticated;
revoke execute on function public.create_clan(text, text, text, integer, boolean),
  public.join_clan(uuid), public.create_game(text, integer, integer, uuid),
  public.join_game(uuid), public.play_move(uuid, text, integer, text, text),
  public.resign_game(uuid), public.claim_timeout(uuid), public.cancel_game(uuid)
  from anon, public;

-- Echtzeit: Änderungen an Partien sofort an beide Spieler schicken.
do $$ begin
  alter publication supabase_realtime add table public.games;
exception when duplicate_object then null; end $$;
