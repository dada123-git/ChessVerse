-- ChessVerse – Online, Teil 11: Kurznachrichten in der Partie.
-- Nach 001 bis 010 einmal im Supabase-SQL-Editor ausführen (Run).
--
-- Nur feste Sätze (Nummer 0–5, z. B. „Viel Glück!“), kein freier Text.
-- Höchstens eine Nachricht alle 3 Sekunden pro Spieler und Partie.

create table if not exists public.game_emotes (
  id bigint generated always as identity primary key,
  game_id uuid not null references public.games (id) on delete cascade,
  player_id uuid not null references public.profiles (id) on delete cascade,
  code smallint not null check (code between 0 and 5),
  sent_at timestamptz not null default now()
);
create index if not exists game_emotes_game on public.game_emotes (game_id, id);

alter table public.game_emotes enable row level security;
-- Lesen darf, wer die Partie sehen darf (Spieler, Zuschauer laut games-Regeln).
drop policy if exists "kurznachrichten lesen" on public.game_emotes;
create policy "kurznachrichten lesen" on public.game_emotes for select to authenticated using (
  exists (select 1 from public.games g where g.id = game_id));
revoke all on public.game_emotes from anon, authenticated;
grant select on public.game_emotes to authenticated;

create or replace function public.send_game_emote(p_game uuid, p_code integer)
returns public.game_emotes language plpgsql security definer set search_path = public as $$
declare g public.games; e public.game_emotes; me uuid := auth.uid();
begin
  if p_code not between 0 and 5 then raise exception 'Unbekannte Nachricht'; end if;
  select * into g from games where id = p_game;
  if g.id is null or me is distinct from g.white_id and me is distinct from g.black_id then
    raise exception 'Nicht deine Partie';
  end if;
  if g.status not in ('active', 'finished') then raise exception 'Partie läuft nicht'; end if;
  if g.status = 'finished' and g.ended_at < now() - interval '10 minutes' then
    raise exception 'Partie ist schon länger vorbei';
  end if;
  if exists (select 1 from game_emotes where game_id = p_game and player_id = me
               and sent_at > now() - interval '3 seconds') then
    raise exception 'Bitte kurz warten';
  end if;
  insert into game_emotes (game_id, player_id, code) values (p_game, me, p_code) returning * into e;
  return e;
end $$;

grant execute on function public.send_game_emote(uuid, integer) to authenticated;
revoke execute on function public.send_game_emote(uuid, integer) from anon, public;

do $$ begin
  alter publication supabase_realtime add table public.game_emotes;
exception when others then null;
end $$;
