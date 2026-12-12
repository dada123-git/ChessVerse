-- ChessVerse – Online, Teil 3: Zugprüfung auf dem Server.
-- Nach 001 und 002 einmal im Supabase-SQL-Editor ausführen (Run).
-- Danach prüft der Server jeden Online-Zug selbst (Regeln wie in der App)
-- und erkennt Matt und Patt selbst. Ein manipuliertes Programm kann dann
-- weder ungültige Züge spielen noch sich einfach einen Sieg eintragen.

alter table public.games add column if not exists fen text;

do $$ begin
  if not exists (select 1 from pg_type where typname = 'cv_pos' and typnamespace = 'public'::regnamespace) then
    create type public.cv_pos as (b text[], w boolean, castle text, ep integer, half integer, full_move integer);
  end if;
end $$;

-- Felder: 0 = a1, 7 = h1, 56 = a8, 63 = h8. Im Array b steht Feld s an Stelle s+1.

create or replace function public._cv_sq(s integer) returns text
language sql immutable as $$ select chr(97 + s % 8) || (s / 8 + 1)::text $$;

create or replace function public._cv_from_fen(p_fen text) returns public.cv_pos
language plpgsql immutable as $$
declare parts text[] := regexp_split_to_array(trim(p_fen), '\s+');
        rows text[]; b text[] := array_fill('.'::text, array[64]);
        r integer; f integer; i integer; c text; pos public.cv_pos;
begin
  rows := string_to_array(parts[1], '/');
  for r in 0..7 loop
    f := 0;
    for i in 1..length(rows[8 - r]) loop
      c := substr(rows[8 - r], i, 1);
      if c ~ '[1-8]' then f := f + c::integer;
      else b[r * 8 + f + 1] := c; f := f + 1; end if;
    end loop;
  end loop;
  pos.b := b;
  pos.w := coalesce(parts[2], 'w') = 'w';
  pos.castle := coalesce(parts[3], '-');
  pos.ep := case when coalesce(parts[4], '-') = '-' then -1
                 else (ascii(substr(parts[4], 1, 1)) - 97) + (substr(parts[4], 2, 1)::integer - 1) * 8 end;
  pos.half := coalesce(parts[5], '0')::integer;
  pos.full_move := coalesce(parts[6], '1')::integer;
  return pos;
end $$;

create or replace function public._cv_to_fen(pos public.cv_pos) returns text
language plpgsql immutable as $$
declare out text := ''; r integer; f integer; e integer; c text;
begin
  for r in reverse 7..0 loop
    e := 0;
    for f in 0..7 loop
      c := pos.b[r * 8 + f + 1];
      if c = '.' then e := e + 1;
      else
        if e > 0 then out := out || e::text; e := 0; end if;
        out := out || c;
      end if;
    end loop;
    if e > 0 then out := out || e::text; end if;
    if r > 0 then out := out || '/'; end if;
  end loop;
  return out || ' ' || case when pos.w then 'w' else 'b' end || ' ' ||
         case when coalesce(pos.castle, '') = '' then '-' else pos.castle end || ' ' ||
         case when pos.ep < 0 then '-' else public._cv_sq(pos.ep) end || ' ' ||
         pos.half::text || ' ' || pos.full_move::text;
end $$;

-- Wird Feld s von Weiß (by_white) bzw. Schwarz angegriffen?
create or replace function public._cv_attacked(b text[], s integer, by_white boolean) returns boolean
language plpgsql immutable as $$
declare f integer := s % 8; r integer := s / 8; nf integer; nr integer; p text; d integer[];
        pawn text := case when by_white then 'P' else 'p' end;
        knight text := case when by_white then 'N' else 'n' end;
        bishop text := case when by_white then 'B' else 'b' end;
        rook text := case when by_white then 'R' else 'r' end;
        queen text := case when by_white then 'Q' else 'q' end;
        king text := case when by_white then 'K' else 'k' end;
begin
  nr := case when by_white then r - 1 else r + 1 end;
  if nr between 0 and 7 then
    if f > 0 and b[nr * 8 + f] = pawn then return true; end if;
    if f < 7 and b[nr * 8 + f + 2] = pawn then return true; end if;
  end if;
  foreach d slice 1 in array array[[1,2],[2,1],[-1,2],[-2,1],[1,-2],[2,-1],[-1,-2],[-2,-1]] loop
    nf := f + d[1]; nr := r + d[2];
    if nf between 0 and 7 and nr between 0 and 7 and b[nr * 8 + nf + 1] = knight then return true; end if;
  end loop;
  foreach d slice 1 in array array[[1,0],[-1,0],[0,1],[0,-1],[1,1],[1,-1],[-1,1],[-1,-1]] loop
    nf := f + d[1]; nr := r + d[2];
    if nf between 0 and 7 and nr between 0 and 7 and b[nr * 8 + nf + 1] = king then return true; end if;
  end loop;
  foreach d slice 1 in array array[[1,0],[-1,0],[0,1],[0,-1]] loop
    nf := f + d[1]; nr := r + d[2];
    while nf between 0 and 7 and nr between 0 and 7 loop
      p := b[nr * 8 + nf + 1];
      if p <> '.' then
        if p = rook or p = queen then return true; end if;
        exit;
      end if;
      nf := nf + d[1]; nr := nr + d[2];
    end loop;
  end loop;
  foreach d slice 1 in array array[[1,1],[1,-1],[-1,1],[-1,-1]] loop
    nf := f + d[1]; nr := r + d[2];
    while nf between 0 and 7 and nr between 0 and 7 loop
      p := b[nr * 8 + nf + 1];
      if p <> '.' then
        if p = bishop or p = queen then return true; end if;
        exit;
      end if;
      nf := nf + d[1]; nr := nr + d[2];
    end loop;
  end loop;
  return false;
end $$;

-- Zug ausführen (ohne Prüfung). uci z. B. e2e4, e7e8q, e1g1.
create or replace function public._cv_make(pos public.cv_pos, uci text) returns public.cv_pos
language plpgsql immutable as $$
declare b text[] := pos.b; fr integer; t integer; promo text := nullif(substr(uci, 5, 1), '');
        p text; cap text; c text := pos.castle; np public.cv_pos;
begin
  fr := (ascii(substr(uci, 1, 1)) - 97) + (substr(uci, 2, 1)::integer - 1) * 8;
  t := (ascii(substr(uci, 3, 1)) - 97) + (substr(uci, 4, 1)::integer - 1) * 8;
  p := b[fr + 1]; cap := b[t + 1];
  if upper(p) = 'P' and t = pos.ep and cap = '.' then
    b[t + (case when pos.w then -8 else 8 end) + 1] := '.';
    cap := 'x';
  end if;
  b[t + 1] := case when promo is null then p when pos.w then upper(promo) else lower(promo) end;
  b[fr + 1] := '.';
  if upper(p) = 'K' and abs(t - fr) = 2 then
    if t = 6 then b[8] := '.'; b[6] := 'R';
    elsif t = 2 then b[1] := '.'; b[4] := 'R';
    elsif t = 62 then b[64] := '.'; b[62] := 'r';
    elsif t = 58 then b[57] := '.'; b[60] := 'r';
    end if;
  end if;
  if p = 'K' then c := replace(replace(c, 'K', ''), 'Q', ''); end if;
  if p = 'k' then c := replace(replace(c, 'k', ''), 'q', ''); end if;
  if fr = 7 or t = 7 then c := replace(c, 'K', ''); end if;
  if fr = 0 or t = 0 then c := replace(c, 'Q', ''); end if;
  if fr = 63 or t = 63 then c := replace(c, 'k', ''); end if;
  if fr = 56 or t = 56 then c := replace(c, 'q', ''); end if;
  c := replace(c, '-', '');
  np.b := b;
  np.w := not pos.w;
  np.castle := case when c = '' then '-' else c end;
  np.ep := case when upper(p) = 'P' and abs(t - fr) = 16 then (t + fr) / 2 else -1 end;
  np.half := case when upper(p) = 'P' or cap <> '.' then 0 else pos.half + 1 end;
  np.full_move := pos.full_move + case when pos.w then 0 else 1 end;
  return np;
end $$;

-- Alle erlaubten Züge (UCI) der Seite am Zug.
create or replace function public._cv_legal(pos public.cv_pos) returns text[]
language plpgsql immutable as $$
declare b text[] := pos.b; w boolean := pos.w; out text[] := '{}'; cand text[] := '{}';
        s integer; f integer; r integer; nf integer; nr integer; t integer; p text; q text;
        d integer[]; dir integer; m text; np public.cv_pos; k integer; promo text;
        dirs integer[];
begin
  for s in 0..63 loop
    p := b[s + 1];
    continue when p = '.' or (p ~ '[A-Z]') <> w;
    f := s % 8; r := s / 8;
    if upper(p) = 'P' then
      dir := case when w then 1 else -1 end;
      t := s + 8 * dir;
      if t between 0 and 63 and b[t + 1] = '.' then
        if t / 8 in (0, 7) then
          foreach promo in array array['q','r','b','n'] loop cand := cand || (public._cv_sq(s) || public._cv_sq(t) || promo); end loop;
        else
          cand := cand || (public._cv_sq(s) || public._cv_sq(t));
          if ((w and r = 1) or (not w and r = 6)) and b[t + 8 * dir + 1] = '.' then
            cand := cand || (public._cv_sq(s) || public._cv_sq(t + 8 * dir));
          end if;
        end if;
      end if;
      foreach nf in array array[f - 1, f + 1] loop
        continue when nf < 0 or nf > 7;
        nr := r + dir;
        continue when nr < 0 or nr > 7;
        t := nr * 8 + nf; q := b[t + 1];
        if (q <> '.' and (q ~ '[A-Z]') <> w) or t = pos.ep then
          if nr in (0, 7) then
            foreach promo in array array['q','r','b','n'] loop cand := cand || (public._cv_sq(s) || public._cv_sq(t) || promo); end loop;
          else
            cand := cand || (public._cv_sq(s) || public._cv_sq(t));
          end if;
        end if;
      end loop;
    elsif upper(p) in ('N', 'K') then
      dirs := case when upper(p) = 'N'
                then array[[1,2],[2,1],[-1,2],[-2,1],[1,-2],[2,-1],[-1,-2],[-2,-1]]
                else array[[1,0],[-1,0],[0,1],[0,-1],[1,1],[1,-1],[-1,1],[-1,-1]] end;
      foreach d slice 1 in array dirs loop
        nf := f + d[1]; nr := r + d[2];
        continue when nf < 0 or nf > 7 or nr < 0 or nr > 7;
        t := nr * 8 + nf; q := b[t + 1];
        if q = '.' or (q ~ '[A-Z]') <> w then cand := cand || (public._cv_sq(s) || public._cv_sq(t)); end if;
      end loop;
      if p = 'K' and s = 4 and not public._cv_attacked(b, 4, false) then
        if position('K' in pos.castle) > 0 and b[6] = '.' and b[7] = '.' and b[8] = 'R'
           and not public._cv_attacked(b, 5, false) then cand := cand || 'e1g1'::text; end if;
        if position('Q' in pos.castle) > 0 and b[4] = '.' and b[3] = '.' and b[2] = '.' and b[1] = 'R'
           and not public._cv_attacked(b, 3, false) then cand := cand || 'e1c1'::text; end if;
      elsif p = 'k' and s = 60 and not public._cv_attacked(b, 60, true) then
        if position('k' in pos.castle) > 0 and b[62] = '.' and b[63] = '.' and b[64] = 'r'
           and not public._cv_attacked(b, 61, true) then cand := cand || 'e8g8'::text; end if;
        if position('q' in pos.castle) > 0 and b[60] = '.' and b[59] = '.' and b[58] = '.' and b[57] = 'r'
           and not public._cv_attacked(b, 59, true) then cand := cand || 'e8c8'::text; end if;
      end if;
    else
      dirs := case upper(p)
                when 'R' then array[[1,0],[-1,0],[0,1],[0,-1]]
                when 'B' then array[[1,1],[1,-1],[-1,1],[-1,-1]]
                else array[[1,0],[-1,0],[0,1],[0,-1],[1,1],[1,-1],[-1,1],[-1,-1]] end;
      foreach d slice 1 in array dirs loop
        nf := f + d[1]; nr := r + d[2];
        while nf between 0 and 7 and nr between 0 and 7 loop
          t := nr * 8 + nf; q := b[t + 1];
          if q = '.' then cand := cand || (public._cv_sq(s) || public._cv_sq(t));
          else
            if (q ~ '[A-Z]') <> w then cand := cand || (public._cv_sq(s) || public._cv_sq(t)); end if;
            exit;
          end if;
          nf := nf + d[1]; nr := nr + d[2];
        end loop;
      end loop;
    end if;
  end loop;
  foreach m in array cand loop
    np := public._cv_make(pos, m);
    k := array_position(np.b, case when w then 'K' else 'k' end) - 1;
    if k is not null and not public._cv_attacked(np.b, k, not w) then out := out || m; end if;
  end loop;
  return out;
end $$;

create or replace function public._cv_in_check(pos public.cv_pos) returns boolean
language sql immutable as $$
  select public._cv_attacked(pos.b, array_position(pos.b, case when pos.w then 'K' else 'k' end) - 1, not pos.w)
$$;

-- Stellung einer Partie (aus fen oder aus allen Zügen nachgespielt).
create or replace function public._cv_game_pos(g public.games) returns public.cv_pos
language plpgsql stable as $$
declare pos public.cv_pos; m text;
begin
  if g.fen is not null then return public._cv_from_fen(g.fen); end if;
  pos := public._cv_from_fen('rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1');
  foreach m in array coalesce(g.moves, '{}') loop pos := public._cv_make(pos, m); end loop;
  return pos;
end $$;

revoke all on function public._cv_sq(integer), public._cv_from_fen(text), public._cv_to_fen(public.cv_pos),
  public._cv_attacked(text[], integer, boolean), public._cv_make(public.cv_pos, text),
  public._cv_legal(public.cv_pos), public._cv_in_check(public.cv_pos), public._cv_game_pos(public.games)
  from public, anon, authenticated;

-- play_move neu: Zug prüfen, Matt/Patt selbst erkennen.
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
