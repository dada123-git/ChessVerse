-- ChessVerse – Online, Teil 4: Remis anbieten.
-- Nach 001, 002 und 003 einmal im Supabase-SQL-Editor ausführen (Run).

alter table public.games add column if not exists draw_offer uuid references public.profiles (id) on delete set null;

-- Remis anbieten. Das Angebot gilt bis zum nächsten Zug.
create or replace function public.offer_draw(p_game uuid)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid();
begin
  select * into g from games where id = p_game for update;
  if g.id is null or (me is distinct from g.white_id and me is distinct from g.black_id) then
    raise exception 'Nicht deine Partie';
  end if;
  if g.status <> 'active' then raise exception 'Partie läuft nicht'; end if;
  if g.draw_offer is not null then return g; end if;
  update games set draw_offer = me where id = p_game returning * into g;
  return g;
end $$;

-- Auf das Angebot des Gegners antworten.
create or replace function public.answer_draw(p_game uuid, p_accept boolean)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid();
begin
  select * into g from games where id = p_game for update;
  if g.id is null or (me is distinct from g.white_id and me is distinct from g.black_id) then
    raise exception 'Nicht deine Partie';
  end if;
  if g.status <> 'active' then raise exception 'Partie läuft nicht'; end if;
  if g.draw_offer is null or g.draw_offer = me then raise exception 'Kein Remis-Angebot'; end if;
  update games set draw_offer = null where id = p_game returning * into g;
  if p_accept then return public._finish(p_game, '1/2-1/2', 'agreement'); end if;
  return g;
end $$;

revoke all on function public.offer_draw(uuid), public.answer_draw(uuid, boolean) from public, anon;
grant execute on function public.offer_draw(uuid), public.answer_draw(uuid, boolean) to authenticated;

-- play_move: wie in 003, ein Zug zieht ein offenes Remis-Angebot zurück.
create or replace function public.play_move(p_game uuid, p_uci text, p_ply integer,
    p_end_result text default null, p_end_reason text default null)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid(); n integer; white_to_move boolean;
        spent integer; left_ms integer; pos public.cv_pos; np public.cv_pos;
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
  pos := public._cv_game_pos(g);
  if not (p_uci = any (public._cv_legal(pos))) then raise exception 'Ungültiger Zug'; end if;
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
  np := public._cv_make(pos, p_uci);
  update games set
      moves = moves || p_uci,
      fen = public._cv_to_fen(np),
      draw_offer = null,
      white_ms = case when white_to_move then left_ms + increment_ms else white_ms end,
      black_ms = case when white_to_move then black_ms else left_ms + increment_ms end,
      last_move_at = now()
    where id = p_game returning * into g;
  -- Matt und Patt erkennt der Server selbst.
  if cardinality(public._cv_legal(np)) = 0 then
    if public._cv_in_check(np) then
      return public._finish(p_game, case when white_to_move then '1-0' else '0-1' end, 'checkmate');
    end if;
    return public._finish(p_game, '1/2-1/2', 'stalemate');
  end if;
  -- Andere Spielenden (Wiederholung, 50 Züge, zu wenig Material) meldet die App –
  -- aber nur als Remis.
  if p_end_result = '1/2-1/2' and p_end_reason in ('repetition', 'fiftyMoves', 'insufficientMaterial') then
    return public._finish(p_game, '1/2-1/2', p_end_reason);
  end if;
  return g;
end $$;
