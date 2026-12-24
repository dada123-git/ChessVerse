-- ChessRegent: Bots KOMPLETT entfernen (nur wenn du sie nie wieder willst).
-- Zum nur Abschalten reicht der Schalter in der App (Profil → Konto →
-- „Online-Gegner (Bots)“) – dann bleiben die Konten, spielen aber nicht mehr.
--
-- Löscht alle 640 Bot-Konten samt Profil und Wertungen. Partien gegen Bots
-- bleiben im Verlauf (Gegner dann ohne Namen).

update public.bot_settings set enabled = false where id = 1;
delete from auth.users
 where id in (select player_id from public.bot_players);
select count(*) as bots_uebrig from public.bot_players;
