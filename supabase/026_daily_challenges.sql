-- ChessRegent – Online, Teil 26: mehrere Fernschach-Herausforderungen.
-- Nach 001 bis 025 einmal im Supabase-SQL-Editor ausführen (Run).
-- Mehrfaches Ausführen schadet nicht.
--
-- Bisher hat jede neue Herausforderung alle eigenen offenen gelöscht. Wer
-- einem Freund 24 Stunden pro Zug anbot und danach eine schnelle Partie
-- suchte, zog die erste Einladung damit ungewollt zurück.
-- Jetzt bleiben offene Fernpartien (ab 1 Tag pro Zug) 3 Tage bestehen,
-- höchstens 10 gleichzeitig und je Empfänger nur eine.

create or replace function public.create_game(p_color text, p_initial_ms integer,
    p_increment_ms integer default 0, p_invited uuid default null)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid(); white boolean;
begin
  if me is null then raise exception 'nicht angemeldet'; end if;
  white := case p_color when 'white' then true when 'black' then false else random() < 0.5 end;
  -- Alte offene Herausforderungen von mir aufräumen.
  update games set status = 'aborted', ended_at = now()
    where created_by = me and status = 'waiting'
      and (initial_ms < 86400000
           or created_at <= now() - interval '3 days'
           or (p_initial_ms >= 86400000 and invited_id is not distinct from p_invited));
  if p_initial_ms >= 86400000
     and (select count(*) from games where created_by = me and status = 'waiting') >= 10 then
    raise exception 'Zu viele offene Herausforderungen';
  end if;
  insert into games (white_id, black_id, invited_id, created_by, initial_ms, increment_ms,
                     white_ms, black_ms)
    values (case when white then me end, case when white then null else me end,
            p_invited, me, p_initial_ms, p_increment_ms, p_initial_ms, p_initial_ms)
    returning * into g;
  return g;
end $$;

-- Schnellsuche wie in 007, nur bleiben auch hier offene Fernpartien stehen.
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
      where created_by = me and status = 'waiting' and initial_ms < 86400000;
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

-- Kontrolle: beide Funktionen sind da.
select proname as funktion from pg_proc
 where pronamespace = 'public'::regnamespace and proname in ('create_game', 'quick_match')
 order by 1;
