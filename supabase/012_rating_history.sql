-- ChessVerse – Online, Teil 12: Wertung pro Partie merken (für die Online-Statistik).
-- Nach 001 bis 011 einmal im Supabase-SQL-Editor ausführen (Run).
--
-- Neue Spalten in games: Wertung nach der Partie und Änderung (+/-) für Weiß und Schwarz.
-- _finish ist dieselbe Funktion wie in 005, schreibt die Werte jetzt zusätzlich mit.

alter table public.games add column if not exists white_rating integer;
alter table public.games add column if not exists black_rating integer;
alter table public.games add column if not exists white_change integer;
alter table public.games add column if not exists black_change integer;

create or replace function public._finish(p_game uuid, p_result text, p_reason text)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; rw integer; rb integer; nw integer; nb integer; ew float; sw float;
        k integer := 32; a public.arenas; p uuid; s float;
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
    nw := greatest(100, rw + round(k * (sw - ew))::int);
    nb := greatest(100, rb + round(k * ((1 - sw) - (1 - ew)))::int);
    update profiles set rating = nw, games_played = games_played + 1 where id = g.white_id;
    update profiles set rating = nb, games_played = games_played + 1 where id = g.black_id;
    update games set white_rating = nw, black_rating = nb,
                     white_change = nw - rw, black_change = nb - rb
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
