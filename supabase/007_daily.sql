-- ChessVerse – Online, Teil 7: Fernschach (Tage pro Zug).
-- Nach 001 bis 006 einmal im Supabase-SQL-Editor ausführen (Run).
--
-- Eine Fernpartie ist jede Partie mit mindestens einem Tag Bedenkzeit
-- (initial_ms >= 86 400 000). Nach jedem Zug steht die Uhr wieder auf voll:
-- Jeder Zug hat also die ganze Zeit (z. B. 3 Tage). Ohne Zuschlag.

-- Bedenkzeit bis 7 Tage erlauben (vorher höchstens 60 Minuten).
alter table public.games drop constraint if exists games_initial_ms_check;
alter table public.games add constraint games_initial_ms_check
  check (initial_ms between 60000 and 604800000);

-- Uhr nach jedem Zug zurücksetzen (läuft innerhalb von play_move).
create or replace function public._cv_daily_clock()
returns trigger language plpgsql as $$
begin
  if new.initial_ms >= 86400000
     and coalesce(array_length(new.moves, 1), 0) > coalesce(array_length(old.moves, 1), 0) then
    new.white_ms := new.initial_ms;
    new.black_ms := new.initial_ms;
  end if;
  return new;
end $$;

drop trigger if exists games_daily_clock on public.games;
create trigger games_daily_clock before update of moves on public.games
  for each row execute function public._cv_daily_clock();

-- Neue Herausforderungen: Bedenkzeit prüfen (1–60 Minuten oder 1, 2, 3, 5, 7 Tage).
create or replace function public._cv_check_time()
returns trigger language plpgsql as $$
begin
  if new.initial_ms >= 86400000 then
    if new.initial_ms not in (86400000, 172800000, 259200000, 432000000, 604800000) then
      raise exception 'Ungültige Bedenkzeit';
    end if;
    new.increment_ms := 0;
  elsif new.initial_ms < 60000 or new.initial_ms > 3600000
        or new.increment_ms < 0 or new.increment_ms > 60000 then
    raise exception 'Ungültige Bedenkzeit';
  end if;
  return new;
end $$;

drop trigger if exists games_check_time on public.games;
create trigger games_check_time before insert on public.games
  for each row execute function public._cv_check_time();

-- Zeit abgelaufen? Wie in 001, aber eine Fernpartie wird erst abgebrochen,
-- wenn der erste Zug länger als die ganze Bedenkzeit auf sich warten lässt.
create or replace function public.claim_timeout(p_game uuid)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid(); n integer; white_to_move boolean; left_ms bigint;
        start_wait interval;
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
             - (extract(epoch from (now() - g.last_move_at)) * 1000)::bigint;
  if n < 2 then
    start_wait := case when g.initial_ms >= 86400000
                       then make_interval(secs => g.initial_ms / 1000.0)
                       else interval '60 seconds' end;
    if now() - g.last_move_at > start_wait then
      update games set status = 'aborted', reason = 'no_start', ended_at = now()
        where id = p_game returning * into g;
    end if;
    return g;
  end if;
  if left_ms > 0 then return g; end if;
  return public._finish(p_game, case when white_to_move then '0-1' else '1-0' end, 'timeout');
end $$;

-- Schnellsuche: offene Fern-Herausforderungen bleiben 3 Tage findbar
-- (normale weiterhin 10 Minuten).
create or replace function public.quick_match(p_initial_ms integer, p_increment_ms integer default 0)
returns public.games language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); my_rating integer; g public.games;
begin
  if me is null then raise exception 'nicht angemeldet'; end if;
  select rating into my_rating from profiles where id = me;
  select ga.* into g from games ga join profiles p on p.id = ga.created_by
   where ga.status = 'waiting' and ga.invited_id is null and ga.created_by <> me
     and ga.initial_ms = p_initial_ms and ga.increment_ms = p_increment_ms
     and ga.created_at > now() - case when p_initial_ms >= 86400000
                                      then interval '3 days' else interval '10 minutes' end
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
