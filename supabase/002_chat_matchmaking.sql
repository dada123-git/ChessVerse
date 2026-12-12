-- ChessVerse Online – Teil 2 (Alpha 0.21): Chat und Schnellsuche.
-- Nach 001_online.sql einmal im Supabase SQL-Editor ausführen („Run“).

-- ---------------------------------------------------------------- Chat
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  from_id uuid not null references public.profiles (id) on delete cascade,
  to_id uuid references public.profiles (id) on delete cascade,
  clan_id uuid references public.clans (id) on delete cascade,
  text text not null check (char_length(trim(text)) between 1 and 300),
  reported boolean not null default false,
  sent_at timestamptz not null default now(),
  -- Entweder an einen Freund ODER in den Clan.
  check ((to_id is null) <> (clan_id is null))
);
create index if not exists messages_to on public.messages (to_id, sent_at desc);
create index if not exists messages_from on public.messages (from_id, sent_at desc);
create index if not exists messages_clan on public.messages (clan_id, sent_at desc);

-- Sind zwei Spieler bestätigte Freunde?
create or replace function public.are_friends(a uuid, b uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from friendships
     where status = 'accepted'
       and ((requester = a and addressee = b) or (requester = b and addressee = a)));
$$;

-- Ist der Spieler Mitglied im Clan?
create or replace function public.is_clan_member(p uuid, c uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from clan_members where player_id = p and clan_id = c);
$$;

alter table public.messages enable row level security;
drop policy if exists "nachrichten lesen" on public.messages;
create policy "nachrichten lesen" on public.messages for select to authenticated using (
  from_id = auth.uid() or to_id = auth.uid()
  or (clan_id is not null and public.is_clan_member(auth.uid(), clan_id)));
drop policy if exists "nachricht schreiben" on public.messages;
create policy "nachricht schreiben" on public.messages for insert to authenticated with check (
  from_id = auth.uid() and reported = false
  and ((to_id is not null and public.are_friends(auth.uid(), to_id))
       or (clan_id is not null and public.is_clan_member(auth.uid(), clan_id))));
drop policy if exists "eigene nachricht loeschen" on public.messages;
create policy "eigene nachricht loeschen" on public.messages
  for delete to authenticated using (from_id = auth.uid());

revoke all on public.messages from anon, authenticated;
grant select, insert, delete on public.messages to authenticated;

-- Nachricht melden (nur wer sie lesen darf, nicht der Absender).
create or replace function public.report_message(p_message uuid)
returns void language plpgsql security definer set search_path = public as $$
declare m public.messages;
begin
  select * into m from messages where id = p_message;
  if m.id is null or m.from_id = auth.uid() then raise exception 'Nicht erlaubt'; end if;
  if not (m.to_id = auth.uid() or (m.clan_id is not null and is_clan_member(auth.uid(), m.clan_id))) then
    raise exception 'Nicht erlaubt';
  end if;
  update messages set reported = true where id = p_message;
end $$;

-- Spam-Bremse: höchstens 20 Nachrichten pro Minute.
create or replace function public.messages_rate_limit()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from messages
       where from_id = new.from_id and sent_at > now() - interval '1 minute') >= 20 then
    raise exception 'Zu viele Nachrichten, bitte kurz warten';
  end if;
  return new;
end $$;
drop trigger if exists messages_rate on public.messages;
create trigger messages_rate before insert on public.messages
  for each row execute function public.messages_rate_limit();

-- ---------------------------------------------------------------- Schnellsuche
-- Passenden offenen Gegner (gleiche Bedenkzeit, Wertung möglichst nah) finden
-- und sofort beitreten. Gibt es keinen, wird eine offene Herausforderung erstellt.
create or replace function public.quick_match(p_initial_ms integer, p_increment_ms integer default 0)
returns public.games language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); my_rating integer; g public.games;
begin
  if me is null then raise exception 'nicht angemeldet'; end if;
  select rating into my_rating from profiles where id = me;
  select ga.* into g from games ga join profiles p on p.id = ga.created_by
   where ga.status = 'waiting' and ga.invited_id is null and ga.created_by <> me
     and ga.initial_ms = p_initial_ms and ga.increment_ms = p_increment_ms
     and ga.created_at > now() - interval '10 minutes'
   order by abs(p.rating - my_rating), ga.created_at
   limit 1
   for update of ga skip locked;
  if g.id is not null then
    update games set status = 'aborted', ended_at = now()
      where created_by = me and status = 'waiting';
    update games set
        white_id = coalesce(white_id, me),
        black_id = coalesce(black_id, me),
        status = 'active',
        last_move_at = now()
      where id = g.id returning * into g;
    return g;
  end if;
  return public.create_game('random', p_initial_ms, p_increment_ms, null);
end $$;

revoke execute on function public.report_message(uuid), public.quick_match(integer, integer)
  from anon, public;
grant execute on function public.report_message(uuid), public.quick_match(integer, integer)
  to authenticated;
revoke execute on function public.are_friends(uuid, uuid), public.is_clan_member(uuid, uuid)
  from anon, public;
grant execute on function public.are_friends(uuid, uuid), public.is_clan_member(uuid, uuid)
  to authenticated;

-- Echtzeit für neue Nachrichten.
do $$ begin
  alter publication supabase_realtime add table public.messages;
exception when duplicate_object then null; end $$;
