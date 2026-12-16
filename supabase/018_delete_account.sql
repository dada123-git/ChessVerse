-- ChessVerse 018: Online-Konto selbst löschen (Pflicht für Google Play).
-- Ausführen im Supabase-SQL-Editor, nach 017.
-- Löscht das eigene Konto samt Profil, Freunden, Nachrichten, Wertungen,
-- Rätselwertung und Käufe-Einträgen (Quittungen behält der Store).
-- Clan: Anführung geht wie bei „Clan verlassen“ an ein anderes Mitglied.
-- Partien gegen andere bleiben für den Gegner erhalten (ohne Namen).

create or replace function public.delete_my_account()
returns void language plpgsql security definer set search_path = public, auth as $$
declare me uuid := auth.uid();
begin
  if me is null then raise exception 'Nicht angemeldet'; end if;
  perform public.leave_clan();
  -- Partien, die ich angelegt habe, dem Gegner zuordnen, damit sie bleiben.
  update public.games
     set created_by = case when white_id = me then black_id else white_id end
   where created_by = me
     and coalesce(case when white_id = me then black_id else white_id end, me) <> me;
  delete from auth.users where id = me;
end $$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
