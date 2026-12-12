-- ChessVerse – Online, Teil 6: Freunden zuschauen.
-- Nach 001 bis 005 einmal im Supabase-SQL-Editor ausführen (Run).
-- Laufende Partien deiner Freunde darfst du ansehen (nur lesen).

drop policy if exists "freunde zuschauen" on public.games;
create policy "freunde zuschauen" on public.games for select to authenticated using (
  status = 'active'
  and (public.are_friends(auth.uid(), white_id) or public.are_friends(auth.uid(), black_id)));

-- Schneller: beendete Partien eines Spielers (für das Online-Profil).
create index if not exists games_white_ended on public.games (white_id, ended_at desc) where status = 'finished';
create index if not exists games_black_ended on public.games (black_id, ended_at desc) where status = 'finished';
