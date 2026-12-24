-- ChessRegent 023: Online-Gegner, die wie echte Spieler wirken (Bots).
-- Ausführen im Supabase-SQL-Editor, nach 022. Einmal komplett „Run“.
--
-- Was passiert:
-- - 640 Spieler-Konten mit echt wirkenden Namen, Land, Symbol, Farbe,
--   manchmal Profiltext und Lieblingseröffnung, Wertung 400–2000.
--   Sie haben kein Passwort und sind gesperrt: Niemand kann sich damit anmelden.
-- - Welche Konten Bots sind, steht nur in der Tabelle bot_players. Die App
--   kann sie nicht lesen (keine Rechte), nur die Funktionen unten.
-- - Schnellsuche / offene Herausforderung: Findet sich nach einigen Sekunden
--   kein Mensch, nimmt ein Bot mit ähnlicher Wertung an (bot_fill).
-- - Die Züge des Bots rechnet die App der Spielerin aus (wie gegen den
--   Computer) und sendet sie mit bot_move. Der Server prüft jeden Zug.
--
-- Schalter (nur Besitzer, auch in der App unter Profil → Konto):
--   Tabelle bot_settings: enabled (an/aus), wait_seconds (Wartezeit, 3–120),
--   rated (zählen Bot-Partien für die Online-Elo).
-- Ganz entfernen: Datei supabase/bots_entfernen.sql (nur wenn gewünscht).

-- ---------------------------------------------------------------- Tabellen
create table if not exists public.bot_settings (
  id integer primary key default 1 check (id = 1),
  enabled boolean not null default true,
  wait_seconds integer not null default 8 check (wait_seconds between 3 and 120),
  rated boolean not null default true,
  updated_at timestamptz not null default now()
);
insert into public.bot_settings (id) values (1) on conflict do nothing;
alter table public.bot_settings enable row level security;
revoke all on public.bot_settings from anon, authenticated;

create table if not exists public.bot_players (
  player_id uuid primary key references public.profiles (id) on delete cascade,
  tempo real not null default 1 check (tempo between 0.3 and 3),
  active boolean not null default true
);
alter table public.bot_players enable row level security;
revoke all on public.bot_players from anon, authenticated;

create or replace function public._is_bot(p uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select p is not null and exists (select 1 from bot_players where player_id = p and active);
$$;
revoke all on function public._is_bot(uuid) from public, anon, authenticated;

-- ---------------------------------------------------------------- Bots anlegen
create or replace function public._cv_make_bot(p_username text, p_country text, p_avatar text,
    p_color integer, p_bio text, p_opening text, p_base integer, p_days integer,
    p_games integer, p_tempo real)
returns void language plpgsql security definer set search_path = public, auth as $$
declare uid uuid := gen_random_uuid(); since timestamptz;
        sp text; r float8; g integer; total integer := 0;
begin
  if exists (select 1 from profiles where lower(username) = lower(p_username)) then return; end if;
  since := now() - make_interval(days => p_days) - make_interval(mins => (random() * 1400)::int);
  insert into auth.users (instance_id, id, aud, role, email, encrypted_password,
      email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
      confirmation_token, recovery_token, email_change_token_new, email_change, banned_until)
    values ('00000000-0000-0000-0000-000000000000', uid, 'authenticated', 'authenticated',
      'bot-' || replace(uid::text, '-', '') || '@bot.chessregent.local', '',
      since, '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, since, since,
      '', '', '', '', now() + interval '100 years');
  insert into profiles (id) values (uid) on conflict do nothing;
  foreach sp in array array['bullet', 'blitz', 'rapid'] loop
    r := p_base + case sp when 'bullet' then -60 when 'rapid' then 50 else 0 end
         + (random() - 0.5) * 140;
    r := greatest(380, least(2050, r));
    g := greatest(0, (p_games * case sp when 'blitz' then 0.55 when 'rapid' then 0.3 else 0.15 end
                      * (0.5 + random()))::int);
    total := total + g;
    insert into player_ratings (player_id, speed, rating, rd, games, peak, last_played)
      values (uid, sp, r, 55 + random() * 70, g,
              case when g >= 10 then round(r + random() * 90)::int end,
              case when g > 0 then now() - make_interval(hours => (random() * 24 * 20)::int) end)
      on conflict (player_id, speed) do nothing;
  end loop;
  update profiles set
      name = p_username, username = p_username, country = p_country,
      avatar = p_avatar, avatar_color = p_color, bio = p_bio, favorite_opening = p_opening,
      skill = case when p_base < 900 then 'beginner' when p_base < 1500 then 'improver' else 'advanced' end,
      rating = round(p_base)::int, games_played = total, created_at = since,
      last_seen = now() - make_interval(hours => (random() * 72)::int)
    where id = uid;
  insert into bot_players (player_id, tempo) values (uid, p_tempo);
end $$;
revoke all on function public._cv_make_bot(text, text, text, integer, text, text, integer, integer, integer, real)
  from public, anon, authenticated;

-- Nur beim ersten Ausführen anlegen (bei erneutem Run nichts doppelt).
do $$ begin
  if (select count(*) from public.bot_players) = 0 then
    perform public._cv_make_bot(v.u, v.c, v.a, v.col, v.b, v.o, v.base, v.d, v.g, v.t::real)
    from (values
('noah49','CH','king',0,'','',1499,382,65,1.28),
('theo1981','DE','',1,'','najdorf',869,136,28,0.77),
('camilleschach281','FR','pawn',0,'Mal gewinnt man, mal lernt man.','',1495,186,17,1.36),
('tiny_panda1966',null,'pawn',1,'Wieder eingestiegen nach 15 Jahren Pause.','',1208,60,133,1.0),
('pascal',null,'knight',5,'','scotch',1262,41,30,0.74),
('Thijs44','NL','',3,'','',1216,219,8,0.92),
('Bauerkönig','IN','bishop',3,'','petrov',818,127,327,1.08),
('jake41','US','king',null,'','',862,106,134,0.74),
('Springerfreund843','DE','',3,'','',1543,126,220,0.72),
('clara-K','DE','pawn',3,'','dragon',1452,279,19,1.11),
('Paula11',null,'king',4,'','sicilian',640,239,16,1.33),
('dunkleKrähe1980','DE','rook',3,'','reti',1194,181,185,0.75),
('Markusspielt','DE','knight',0,'','',1488,158,91,1.31),
('Lucas.blitz508','FR','knight',null,'','',661,123,45,1.16),
('Christian','DE','bishop',2,'','',1086,355,9,0.78),
('goldeneEule','GB','knight',1,'','',1130,323,19,1.33),
('Hannes1982','DE','rook',2,'','',1036,327,13,0.83),
('BulletNinja146','DE','',4,'Kaffee + Schach = perfekt','dutch',1439,98,198,1.43),
('Mittelspiel901','HR','knight',0,'','scandinavian',791,186,130,0.72),
('xXAntoine77Xx','FR','',3,'','london',1310,371,19,0.77),
('itzLukas','DE','rook',4,'','',1299,329,336,0.7),
('quiet_badger19','FR','bishop',3,'','kings_indian',720,97,174,0.85),
('Denio88','TR','knight',2,'','',952,42,147,0.91),
('lazy_owl870',null,'',null,'','',1195,19,14,1.42),
('Emma49','DE','',null,'','london',783,45,16,0.81),
('Mattheld1969','AT','bishop',0,'gg wp','',1176,32,135,1.12),
('Petermatt1987','DE','',4,'','qgd',1428,91,58,1.24),
('Patt2005','DE','',0,'','',1133,274,185,0.84),
('mrThiago366','BR','pawn',5,'','',1452,223,12,0.78),
('eleniplays','GR','knight',0,'','',1214,253,13,1.0),
('Bauer2011','DE','king',null,'','',1781,273,28,1.19),
('chiara66','IT','rook',0,'','vienna',1226,164,29,1.25),
('ondrej74','CZ','',4,'','',907,134,383,1.27),
('Fesselungfan','DE','rook',3,'','',1059,99,69,1.02),
('vincent_873','DE','',null,'','ruy_lopez',1818,261,44,1.08),
('CheckHunter1991','ES','queen',3,'','',1243,19,20,1.28),
('olena.2000','UA','king',1,'','slav',1114,27,60,0.77),
('nudelholz2001',null,'queen',5,'','',1530,305,49,1.27),
('nordlicht55','DE','',4,'','italian',1358,74,13,1.11),
('Stefan',null,'bishop',1,'','',1703,162,46,0.98),
('PinLord704','US','knight',1,'','',1191,368,24,1.06),
('Konstantin-Schröder','DE','',1,'','',1665,146,26,0.82),
('darkraven','FR','',2,'','nimzo',1160,198,40,0.84),
('xXBohdan52Xx','UA','rook',2,'Spiele meist abends ein paar Blitzpartien.','',1104,351,22,0.88),
('Gabelmeister1985','DE','',3,'','najdorf',908,385,135,1.08),
('Rafael20','BR','',0,'Endspiele sind mein Ding.','',782,145,104,0.68),
('marvin11','DE','pawn',5,'Hobby-Spieler seit 2019.','',1209,128,31,1.4),
('schachmatt1','UA','king',2,'Bitte keine Remisangebote im 5. Zug 😄','',1439,203,9,1.26),
('markushuber','DE','',null,'','',1022,74,9,0.96),
('nikos831','GR','bishop',3,'','caro_kann',1117,180,29,0.93),
('vincentF','DE','king',4,'','italian',1352,231,19,1.26),
('sneakywolf77','DE','rook',3,'','queens_gambit',1265,259,86,0.84),
('Iry262','UA','king',3,'','grunfeld',1332,400,170,1.1),
('luisa44',null,'knight',1,'Bitte keine Remisangebote im 5. Zug 😄','qgd',1605,335,46,1.23),
('kirane4','IN','',1,'','pirc',622,88,125,1.43),
('xXFlorian55Xx','AT','',null,'Ich opfere gern mal was.','',1060,161,91,1.31),
('itzBaris593','TR','king',3,'Bitte keine Remisangebote im 5. Zug 😄','reti',843,168,320,0.92),
('theRyan563','US','pawn',2,'Vereinsspieler, aber online eher locker.','qgd',636,11,107,0.88),
('Lukasspielt55','AT','rook',0,'','london',1471,143,145,0.75),
('Ryan_cr1990','US','',2,'','',1744,400,50,0.94),
('ronja84',null,'king',3,'','',1393,72,116,1.32),
('Sophie.plays742','GB','knight',5,'','french',1018,256,75,0.82),
('benB','DE','knight',4,'','',724,213,205,1.14),
('teetrinker','ES','queen',3,'','caro_kann',1088,282,52,1.04),
('Tanja','DE','bishop',3,'','',948,226,127,1.01),
('ana_chess66','HR','bishop',4,'Mein Ziel: 1500!','reti',593,314,47,1.13),
('andriy_schach99','UA','',4,'','two_knights',552,396,374,1.34),
('gian-matt1965','CH','',3,'Ich opfere gern mal was.','italian',1486,216,26,1.17),
('dunkleKrähe','TR','rook',0,'Vereinsspieler, aber online eher locker.','',910,68,50,1.15),
('Rochadeheld','CZ','',5,'','scandinavian',1038,13,54,0.98),
('lukas.chess','AT','king',3,'','qgd',938,183,24,0.75),
('Melanie347','DE','knight',null,'','',1062,133,45,1.33),
('onure50','TR','king',1,'Spiele am liebsten 10 Minuten.','',1490,115,198,1.1),
('Andréi',null,'king',null,'','',830,150,46,0.69),
('Remisjunkie','DE','queen',5,'','',832,318,12,0.97),
('annafischer','DE','',3,'Vereinsspieler, aber online eher locker.','',1162,86,252,1.33),
('jürgen.ludwig','DE','knight',2,'Vereinsspieler, aber online eher locker.','',818,242,116,0.76),
('Läufer','US','bishop',1,'Mal gewinnt man, mal lernt man.','',928,275,13,1.45),
('PawnHunter1984','DE','queen',2,'','',1207,112,36,0.85),
('wild_owl493','DE','bishop',2,'','',558,258,222,0.87),
('Sebastian-W','DE','king',2,'Mein Ziel: 1500!','qgd',996,376,104,1.13),
('OpeningLord9','IN','king',5,'','',1555,222,274,0.7),
('Emily','GB','',3,'','',1533,21,55,1.26),
('luckyowl78','NL','king',0,'','',1378,56,52,1.28),
('nudelholz99','DE','king',null,'','ruy_lopez',1316,336,427,0.84),
('irynay1988','UA','',1,'','scandinavian',997,250,21,0.89),
('mrDeniz11','TR','king',0,'','',980,396,48,0.67),
('PinHunter33','IN','queen',1,'','',1265,418,405,0.68),
('burake99','TR','bishop',null,'Vereinsspieler, aber online eher locker.','grunfeld',1200,410,139,0.93),
('Nine1996',null,'',null,'','',1351,225,82,1.32),
('tanja_99','DE','king',3,'Wieder eingestiegen nach 15 Jahren Pause.','vienna',1382,328,190,1.2),
('simonlorenz','DE','knight',2,'','',1348,74,51,0.86),
('mrKatharina98',null,'',null,'','',1404,204,79,0.92),
('lorenzo82','IT','pawn',5,'','caro_kann',941,21,156,0.74),
('Fesselungliebe99','DE','rook',null,'Wieder eingestiegen nach 15 Jahren Pause.','',439,22,35,0.73),
('frecherRabe',null,'knight',4,'','',1256,32,18,1.19),
('mriryna34','UA','king',3,'','',575,194,133,1.16),
('schnellerFuchs22','AT','',1,'','italian',1673,156,35,1.34),
('Patt1968','TR','',null,'','petrov',1137,395,306,1.22),
('nudelholz','ES','queen',4,'','',1232,393,15,0.73),
('crazykoala','DE','king',null,'','',1818,308,81,0.87),
('Livio',null,'rook',1,'Love tactics.','',672,212,90,0.71),
('theastrid702','SE','bishop',3,'','',1208,366,187,0.66),
('magdalena_plays27','AT','rook',1,'','',1245,229,55,1.32),
('itzNoah74','CH','rook',5,'','',847,353,250,0.81),
('Emily251','GB','queen',5,'','',1157,80,34,0.86),
('Gambitjunkie','PL','pawn',0,'','',1191,32,187,1.31),
('anton','DE','knight',0,'','',859,351,59,0.88),
('Ashley.963','US','',3,'','',1081,308,18,0.74),
('seraina',null,'queen',1,'','',1019,244,130,1.44),
('Endspielfan','FR','rook',4,'Nur zum Spaß hier :)','',1363,343,20,1.4),
('Johannes_Müller','AT','king',0,'Lieber angreifen als verteidigen.','',1416,402,66,0.79),
('peterplays99','DE','rook',3,'','sicilian',1510,163,14,1.16),
('Claudia360','DE','knight',4,'Lerne gerade die Sizilianische.','',1251,341,103,0.99),
('kubaspielt1969','PL','',2,'','',1281,162,25,1.2),
('Luco1966','FR','knight',null,'Kaffee + Schach = perfekt','',920,409,138,1.14),
('crazy_wolf2003','DE','king',4,'','',1580,77,36,1.41),
('Uwe-spielt52','DE','',4,'','grunfeld',864,46,19,1.0),
('karl.V','DE','queen',4,'','',1382,310,15,0.79),
('Luco2001','ES','bishop',1,'Lerne gerade die Sizilianische.','',1096,66,119,1.28),
('Kai','DE','',0,'','',1174,188,85,1.08),
('henrik_88','DE','queen',5,'Bitte keine Remisangebote im 5. Zug 😄','petrov',869,316,26,1.23),
('marko','HR','king',null,'','kings_gambit',1263,282,24,1.1),
('davidmatt743','DE','',5,'','',1070,159,150,0.82),
('blauerIgel78','DE','',4,'','scotch',655,79,136,1.01),
('Opferfreund','DE','rook',3,'','vienna',944,387,47,0.84),
('Turm66',null,'',1,'','english',1176,372,139,1.28),
('Nico_W','DE','knight',2,'','',737,392,97,1.3),
('yul99','UA','pawn',2,'','',1399,324,66,1.29),
('CheckLord','TR','bishop',null,'','',1718,76,75,0.77),
('RetoF','CH','rook',1,'','',1365,155,66,1.04),
('Gabeljunkie','DE','rook',5,'','',1419,299,80,1.45),
('semschach1967',null,'rook',4,'Love tactics.','',749,37,179,0.9),
('happy_moose','DE','',4,'','',1214,158,163,1.39),
('xXPiotr60Xx',null,'king',3,'','vienna',572,396,71,0.92),
('sleepy_shark97','SE','',2,'','petrov',936,37,277,1.33),
('pommesgabel66',null,'queen',3,'','',1064,242,73,0.7),
('SacBoy1','DE','',2,'','',1485,24,13,1.4),
('Ameli230',null,'knight',0,'','',726,321,10,1.31),
('Nicole1997','DE','rook',0,'','',692,254,54,0.92),
('Andrea','DE','',1,'','scotch',1270,51,71,0.99),
('Giorgos10','GR','',5,'','',1242,352,67,1.25),
('gian.blitz749',null,'rook',1,'','vienna',1882,111,18,0.96),
('Endspielfan276',null,'',4,'','',1026,99,282,1.35),
('itzTheresa55','DE','',0,'gg wp','',804,296,66,0.88),
('listigerFuchs1974','DE','',1,'Schach mit meinem Sohn angefangen.','',1642,415,66,1.23),
('großerElch7','DE','rook',0,'Love tactics.','',1237,106,52,1.09),
('moritz_blitz387','DE','rook',5,'','',1615,155,21,0.97),
('Zugzwangfuchs1993','TR','rook',4,'','ruy_lopez',1232,77,228,1.34),
('Heiko38','DE','pawn',0,'','queens_gambit',1172,200,93,0.85),
('Dirk19','DE','',1,'Schach mit meinem Sohn angefangen.','kings_indian',1288,72,14,0.89),
('Iryna','UA','knight',null,'','',1676,253,110,1.1),
('vojtech68','CZ','rook',5,'','',1212,358,90,0.94),
('daniel.1996','DE','',4,'','scandinavian',1617,30,27,0.88),
('Mariana20','BR','',5,'','',1581,379,439,0.93),
('Lotteo91','NL','',4,'Playing for fun.','scotch',1079,393,188,1.08),
('merle.lange','DE','knight',4,'','',1295,115,36,0.92),
('lazy_fox77',null,'',0,'','',1488,27,278,0.72),
('noah-otto',null,'queen',1,'','scandinavian',400,227,10,0.86),
('Femke.50','NL','pawn',5,'','najdorf',1008,204,214,0.95),
('pia','DE','rook',2,'','',1143,85,464,0.74),
('Eleni5','GR','king',1,'Playing for fun.','',1143,298,41,0.97),
('jessica-899',null,'pawn',4,'','',1363,313,98,1.0),
('itzGreta',null,'knight',5,'','',865,12,23,0.97),
('mutigerFalke','DE','bishop',3,'','',1412,94,57,1.04),
('michael',null,'rook',3,'Lerne gerade die Sizilianische.','slav',924,332,107,0.84),
('lazyraven',null,'king',null,'Nur zum Spaß hier :)','',1003,65,99,1.09),
('PhilippF','DE','',3,'','queens_gambit',918,170,136,1.08),
('tereza65',null,'',0,'gg wp','dragon',1486,255,90,1.17),
('luka','DE','',5,'Turm auf die siebte!','',1137,151,71,0.73),
('lenaF','DE','queen',5,'','najdorf',1165,180,85,1.05),
('wolfgang42','DE','king',0,'','',1023,103,205,1.32),
('benedikt37','DE','knight',5,'','english',1196,380,245,1.42),
('happytiger38','DE','bishop',null,'','',594,85,31,1.22),
('morgenmuffel','DE','rook',null,'','italian',709,41,12,0.66),
('Josh.chess29','US','',3,'','',985,124,65,1.04),
('darkotter2010','ES','king',2,'','vienna',1275,119,176,0.91),
('Königmeister22','DE','rook',2,'Kaffee + Schach = perfekt','petrov',622,214,32,0.82),
('Mehmet__cr1967','TR','queen',5,'','',655,394,190,1.25),
('Hors49','DE','king',2,'','',713,97,269,0.92),
('OpeningNinja2003','DE','rook',5,'','english',1949,201,19,0.75),
('André_H','DE','knight',1,'Kaffee + Schach = perfekt','sicilian',882,242,110,1.13),
('Bohdanchess','UA','queen',4,'','',1523,82,71,1.27),
('beno','DE','bishop',3,'','',1059,177,127,1.32),
('tarasspielt','UA','',3,'','grunfeld',1104,164,55,1.31),
('Krzysztof90','PL','knight',0,'Lieber angreifen als verteidigen.','',1113,124,59,1.28),
('Endspielheld88','DE','',3,'Fernschach-Fan, aber Blitz macht süchtig.','',1433,269,91,1.23),
('quietfalcon37','GB','rook',null,'','pirc',1565,214,88,0.76),
('lukas-_cr','DE','bishop',3,'','petrov',1092,403,213,0.71),
('sop1984','GB','rook',3,'','',992,418,23,0.7),
('itzPia','DE','pawn',5,'','',1304,62,227,1.15),
('Clara72','DE','rook',4,'','',839,187,96,0.87),
('ForkNinja218','PL','rook',null,'','grunfeld',1988,255,11,1.05),
('spätzle',null,'rook',3,'','',1549,232,64,0.73),
('louis.matt1988','FR','',5,'Mein Ziel: 1500!','',706,237,28,0.88),
('hannes1970','DE','knight',null,'','pirc',1004,408,22,1.42),
('Gerd45','DE','',4,'','dutch',1558,262,18,0.76),
('larissa86',null,'rook',2,'','',1148,106,145,1.42),
('morgenmuffel99','CH','queen',0,'','',715,68,17,0.79),
('stefan1993','DE','',1,'','nimzo',1122,234,138,1.43),
('dominik','DE','',3,'','',1402,140,90,1.22),
('Katharina','AT','queen',2,'','',1605,25,91,0.85),
('Giai77','CH','pawn',null,'','',1088,403,290,0.94),
('MateMaster492','DE','knight',null,'','',1128,160,96,1.28),
('itzVolker','DE','',5,'Spiele am liebsten 10 Minuten.','two_knights',1104,301,57,1.07),
('lara97',null,'bishop',5,'','english',1488,347,106,1.03),
('Horst463','DE','rook',4,'','',1394,345,31,0.68),
('TomSchneider','DE','queen',5,'','english',1010,224,135,0.99),
('Vincent49','DE','king',2,'','',1294,274,13,0.84),
('noah_cr99','CH','king',null,'Spiele meist abends ein paar Blitzpartien.','',986,195,46,1.03),
('Stefanie','DE','bishop',0,'Spiele meist abends ein paar Blitzpartien.','',432,380,275,1.21),
('vincent38','DE','pawn',2,'','',850,28,93,1.29),
('Mittelspieljunkie','BR','bishop',3,'','',1230,296,314,1.09),
('Lars89','DE','rook',3,'','nimzo',956,160,77,0.74),
('grumpyshark55','UA','pawn',2,'','queens_gambit',749,157,187,0.99),
('flinkeMaus','TR','knight',5,'Lieber angreifen als verteidigen.','english',1111,261,179,1.08),
('Daan.blitz22','NL','',5,'','',952,185,34,0.79),
('thesarah','AT','queen',3,'','',1035,263,90,1.34),
('Katrin','DE','bishop',null,'','',1246,163,25,0.94),
('jake_86','US','king',null,'','najdorf',489,40,141,0.68),
('ryae','US','',0,'','ruy_lopez',973,189,56,0.66),
('marta','PL','',0,'','petrov',1007,361,46,0.89),
('mrKrzysztof','PL','pawn',0,'','petrov',1128,377,287,1.07),
('Merle50','DE','',5,'Fernschach-Fan, aber Blitz macht süchtig.','',1530,174,15,0.84),
('miriam88','DE','king',3,'','',1299,402,58,1.44),
('manoni11','FR','',3,'','',843,270,89,1.34),
('Marte1994','PL','',5,'','',1310,95,10,1.03),
('Gambitfan','US','bishop',1,'','kings_indian',484,95,272,0.69),
('Emma26','DE','',null,'Bitte keine Remisangebote im 5. Zug 😄','',1428,139,21,1.02),
('johannes24','AT','rook',null,'','',1663,15,412,1.08),
('Dame14','DE','',4,'','',1580,171,15,0.97),
('KingLord39','DE','queen',2,'','grunfeld',1016,318,236,1.3),
('Marvin.688','DE','bishop',3,'','english',1431,379,42,0.68),
('moritzmatt760',null,'queen',5,'Hobby-Spieler seit 2019.','',922,180,36,1.24),
('Till.spielt44','DE','queen',null,'Ich opfere gern mal was.','two_knights',1323,251,28,1.15),
('stilleEule','DE','knight',0,'Ich opfere gern mal was.','',1277,359,31,0.99),
('Daanspielt4','NL','rook',1,'','',1346,311,140,0.69),
('xXjohannes863Xx','AT','knight',5,'','slav',644,294,316,0.84),
('thekiran','IN','king',1,'','',1178,276,107,0.82),
('Agnieszka-blitz99','PL','',2,'','dutch',1159,195,41,1.27),
('philipp_77','DE','bishop',5,'','',1371,221,89,1.44),
('Niklas__cr2011','DE','',3,'Endspiele sind mein Ding.','queens_gambit',1211,382,17,0.83),
('Till_plays','DE','queen',0,'','',1005,72,118,0.72),
('xXbenXx','DE','knight',0,'','',1318,250,51,1.22),
('moritzi','DE','king',0,'','dragon',1104,17,147,1.14),
('saltycat544','AT','',4,'','',1057,128,78,1.2),
('thekerstin32','DE','',2,'','',481,102,316,0.9),
('BulletMaster24',null,'bishop',1,'','caro_kann',1153,109,149,0.94),
('sabine64','DE','knight',1,'','',1161,235,72,0.81),
('Fesselungjunkie97',null,'',0,'Mal gewinnt man, mal lernt man.','',1115,228,21,1.25),
('Sarah_H','AT','',2,'','',1454,368,52,1.02),
('PawnGirl1','DE','bishop',5,'','scandinavian',1153,290,39,0.85),
('Valentinchess','AT','knight',1,'','',2000,61,26,1.39),
('Danielblitz77','DE','knight',null,'','',1797,194,75,0.78),
('seraina-_cr75','CH','bishop',0,'','kings_gambit',1341,7,84,1.01),
('thematthias2006',null,'knight',4,'gg wp','',657,77,58,1.45),
('Marco-W','DE','rook',0,'','',1161,20,209,0.84),
('xXpaulaXx','DE','rook',0,'','english',1085,369,41,1.05),
('Fabianmatt1974','DE','king',0,'Lieber angreifen als verteidigen.','',1247,43,35,0.98),
('Sascha-1989','DE','queen',4,'','two_knights',981,391,66,0.96),
('Schachliebe14','TR','bishop',3,'','',835,130,19,1.02),
('Lucíe','ES','',3,'','',814,39,30,0.93),
('PawnGirl','DE','',1,'','scandinavian',1047,266,36,0.85),
('emma',null,'',1,'','',583,24,175,1.01),
('sanne33',null,'pawn',3,'Love tactics.','',1114,328,217,1.32),
('xXolaXx',null,'',2,'','kings_gambit',1076,283,68,1.22),
('frozen_raven','DE','knight',4,'Nur zum Spaß hier :)','slav',1327,235,45,0.83),
('klaus','DE','king',2,'','',774,169,85,0.84),
('mattee91','IT','',0,'gg wp','',1368,245,116,0.79),
('johannes94',null,'pawn',5,'','',822,80,23,0.69),
('konstantin-müller','DE','king',1,'Fernschach-Fan, aber Blitz macht süchtig.','slav',465,275,138,1.14),
('Kevin.Fuchs','DE','rook',1,'','french',1307,148,284,1.18),
('lazy_raven','CH','',null,'Vereinsspieler, aber online eher locker.','',1084,12,62,1.0),
('sem17','NL','',0,'','',1651,86,20,1.22),
('Tobias_47','DE','queen',null,'Schach mit meinem Sohn angefangen.','',1584,117,35,1.2),
('kaffeeundschach',null,'',2,'','',859,232,97,0.71),
('Ece',null,'',2,'Playing for fun.','kings_gambit',1415,200,50,1.1),
('realnico','DE','bishop',4,'','',1007,6,264,0.87),
('Camille-schach','FR','',4,'','',1439,391,283,1.13),
('mrHeike',null,'bishop',null,'','two_knights',962,103,127,1.11),
('Gianplays77','CH','',null,'','',1008,405,133,1.43),
('HolgerK','DE','rook',3,'','',1186,192,323,0.85),
('henrikkraus','DE','knight',2,'','scandinavian',1190,307,18,1.17),
('Uwe.K','DE','',5,'','',1572,97,20,0.77),
('magdalena53','AT','',5,'','grunfeld',452,417,109,0.77),
('Selie',null,'king',2,'','english',1359,354,87,1.14),
('quietwolf144','DE','bishop',5,'Bitte keine Remisangebote im 5. Zug 😄','',1365,235,51,1.1),
('david.chess','DE','',5,'','',1120,317,317,1.35),
('BlitzLord','DE','',2,'','',1415,168,9,1.23),
('jakematt','GB','',3,'','',1278,325,132,1.19),
('björn.N','DE','knight',null,'','vienna',892,373,45,1.44),
('Nina.Keller','CH','queen',4,'','italian',1165,205,46,0.96),
('goldeneEule438',null,'bishop',null,'Lieber angreifen als verteidigen.','',1439,182,99,0.71),
('petra_R','DE','',4,'','',1247,254,83,1.29),
('brui66','BR','queen',5,'','',1052,206,21,1.27),
('mariana-77','BR','pawn',null,'','',666,206,23,1.18),
('Astre','SE','bishop',2,'','',1084,225,76,0.94),
('Fesselungmeister','FR','rook',2,'','',1287,84,34,0.91),
('björn_77',null,'king',null,'Bin oft in der Mittagspause online.','',591,257,287,0.89),
('mrlouis','FR','knight',1,'','',1152,393,28,1.23),
('GambitLord627','DE','king',5,'','',976,240,41,0.72),
('Schachfan33',null,'king',2,'','',901,323,13,0.72),
('seraina47',null,'pawn',5,'','',1230,144,15,0.87),
('Robin_K','DE','',3,'','',1661,261,85,0.98),
('mehmet.2000','TR','',5,'','',1293,96,291,1.22),
('Chris52',null,'knight',4,'','kings_gambit',721,281,337,0.73),
('jesse88',null,'knight',3,'','',400,75,102,0.86),
('sleepy_fox','AT','',null,'','vienna',1042,113,152,0.81),
('Dennis','DE','bishop',5,'','',658,282,372,0.98),
('Davide','IT','',1,'Vereinsspieler, aber online eher locker.','',855,7,77,0.93),
('Pattmeister280','DE','',null,'','',859,266,370,0.9),
('Opfermeister849','DE','queen',null,'Kaffee + Schach = perfekt','',1479,320,34,0.84),
('henr','DE','',3,'','',1257,382,31,0.87),
('Patrick1982','DE','bishop',5,'','kings_indian',1259,414,236,0.94),
('xXLena33Xx','DE','king',4,'','london',1258,361,51,0.75),
('Holger.chess',null,'knight',0,'Schach mit meinem Sohn angefangen.','',1359,58,265,0.79),
('goldeneEule47','CH','',4,'','',815,85,24,0.93),
('Jana','DE','pawn',2,'','',1991,255,72,0.74),
('baris81','TR','pawn',5,'gg wp','slav',534,400,144,0.98),
('daan.44','NL','pawn',null,'Playing for fun.','',1159,326,158,0.92),
('Klaus16','DE','',1,'','',1068,299,81,0.99),
('Julien_blitz','FR','',4,'','scotch',834,144,191,1.43),
('holger_254','DE','bishop',null,'','',906,282,27,1.16),
('lorenzo.chess','IT','rook',0,'','qgd',1542,367,20,1.09),
('morgenmuffel44',null,'bishop',null,'','',1542,155,25,1.08),
('Cano','TR','pawn',0,'Spiele am liebsten 10 Minuten.','dragon',827,368,266,0.69),
('realphilipp','DE','',null,'','',697,357,62,1.43),
('MarcoG','DE','king',2,'','',817,292,73,0.73),
('mrelif1980','TR','',4,'Love tactics.','',903,107,256,0.74),
('miriam-2010','DE','',3,'','',1321,273,118,1.45),
('pixelpanda',null,'king',5,'','',1365,71,31,0.7),
('wilderWolf1986','DE','pawn',0,'','',1490,394,153,0.96),
('PawnHunter2','DE','',2,'','',1256,71,126,1.27),
('Pattmeister88','DE','pawn',4,'','',1078,139,77,0.7),
('taras_88','UA','king',4,'','scandinavian',1044,125,181,1.01),
('Anna_44','DE','king',5,'Spiele meist abends ein paar Blitzpartien.','',665,294,43,0.78),
('Jan-653','DE','king',4,'','',804,299,143,1.23),
('Sascha','DE','',0,'','',1271,94,126,1.19),
('mrgian858','CH','',null,'','',1545,90,147,1.09),
('Carmei962','ES','rook',0,'Bin oft in der Mittagspause online.','london',1010,319,75,0.87),
('Marie__cr2','DE','bishop',3,'','scotch',1236,411,155,1.08),
('hei18','DE','queen',4,'','',971,20,249,0.72),
('camille99','FR','pawn',1,'gg wp','',921,11,166,1.16),
('Uwei35','DE','bishop',2,'','',698,159,212,1.17),
('andré-sommer','DE','knight',2,'','',1850,354,74,0.88),
('monika_2002','DE','',5,'Mein Ziel: 1500!','',1001,298,356,0.93),
('Ryani','US','queen',4,'','caro_kann',1001,246,17,1.01),
('PatrickSchröder','DE','king',2,'Endspiele sind mein Ding.','',1373,237,83,0.68),
('listigerFuchs246',null,'king',3,'Mal gewinnt man, mal lernt man.','',1399,60,14,1.37),
('Ralf_cr','DE','',4,'','queens_gambit',1473,168,28,1.05),
('quiet_panda11','DE','',0,'','kings_indian',1682,185,198,1.33),
('Gabelfan','GB','',null,'','',1050,383,140,1.32),
('Endspielfan12','CH','',5,'Fernschach-Fan, aber Blitz macht süchtig.','two_knights',716,255,127,0.84),
('xXCallum33Xx','GB','knight',1,'Endspiele sind mein Ding.','',1612,266,64,1.42),
('agni526',null,'pawn',1,'','',1042,32,8,0.82),
('mary1977','IT','',4,'','',1269,231,51,1.43),
('kleinerBär','DE','',3,'','english',1226,143,53,0.68),
('Erik_chess27','DE','',0,'','najdorf',1535,140,60,1.14),
('Josh',null,'knight',1,'Ich opfere gern mal was.','',1111,396,139,0.94),
('Patrick-Vogel','DE','pawn',3,'','petrov',1273,312,22,1.23),
('listigerFuchs','CH','bishop',3,'','',1078,400,46,0.71),
('peterspielt','DE','',0,'','kings_indian',1106,84,105,0.71),
('Antoino','FR','',0,'Bin oft in der Mittagspause online.','petrov',1281,36,151,0.9),
('magdalena34','AT','pawn',5,'','pirc',1551,201,120,1.44),
('Sophiee22','GB','king',3,'Playing for fun.','scotch',717,22,8,0.66),
('Nico4','DE','rook',5,'','french',1358,388,35,1.28),
('Sebastian.plays3',null,'',5,'','ruy_lopez',1206,399,186,1.43),
('Soph720',null,'rook',2,'Lieber angreifen als verteidigen.','',2000,308,193,0.82),
('fritz_plays44','DE','king',1,'Mal gewinnt man, mal lernt man.','',899,331,16,0.96),
('Florian.43','AT','',2,'Vereinsspieler, aber online eher locker.','',1418,213,151,1.39),
('peterblitz760','DE','bishop',null,'Wieder eingestiegen nach 15 Jahren Pause.','queens_gambit',1013,88,190,0.92),
('leon_lange','DE','queen',2,'','london',808,323,97,0.68),
('GambitBoy839','DE','',null,'','',1155,287,76,1.02),
('Fabian35','DE','pawn',null,'Schach mit meinem Sohn angefangen.','najdorf',1220,204,109,1.3),
('karl-B','DE','knight',1,'Still learning, be nice :)','',862,188,78,0.94),
('robin-44','DE','king',5,'','',827,203,24,1.17),
('Marko21','HR','',5,'Mein Ziel: 1500!','',1356,267,29,0.76),
('daniel_blitz22','DE','',null,'Kaffee + Schach = perfekt','dragon',953,258,77,0.65),
('käsebrot99','DE','queen',null,'','',1105,363,124,1.28),
('Fesselungkönig','IT','pawn',5,'','',836,420,34,0.83),
('tomL','DE','pawn',null,'','caro_kann',1311,6,481,1.17),
('Manoe',null,'',5,'','',1242,229,42,1.05),
('realSven','DE','',3,'Hobby-Spieler seit 2019.','sicilian',992,186,371,0.67),
('Rochadefan99',null,'knight',5,'','sicilian',1565,17,27,1.3),
('leonV','DE','',1,'','najdorf',1339,398,55,1.35),
('johane2002','AT','',3,'','',1321,356,113,1.19),
('FianchettoLover','ES','rook',5,'','',1237,247,179,0.93),
('BlitzLover1986','UA','queen',4,'','',1841,285,25,1.19),
('Bram-1997','NL','knight',0,'Lerne gerade die Sizilianische.','',1229,65,37,1.19),
('Sascha86','DE','rook',4,'','grunfeld',996,49,42,1.11),
('Mittelspielliebe','DE','',5,'','slav',661,191,79,0.92),
('ThomasK','DE','king',0,'','',1170,256,68,1.34),
('ForkGirl22','NL','bishop',2,'','',1033,315,42,0.65),
('ond','CZ','rook',1,'Lerne gerade die Sizilianische.','',1701,203,66,0.67),
('nordlicht571','IN','pawn',3,'','dutch',1754,385,33,0.83),
('carstene66','DE','knight',1,'Turm auf die siebte!','caro_kann',767,261,12,1.31),
('mrEmily','GB','king',null,'','sicilian',861,62,12,1.27),
('MateLord1970',null,'queen',0,'','sicilian',998,218,41,1.26),
('björnblitz1986','DE','pawn',4,'','',1768,69,21,1.37),
('Yusuo1987','TR','bishop',2,'','ruy_lopez',1494,245,67,1.26),
('Daan','NL','rook',2,'','',1445,60,253,1.42),
('Mici71',null,'rook',null,'Schach mit meinem Sohn angefangen.','',1140,41,41,0.83),
('Marii27','DE','rook',3,'','',893,7,235,0.83),
('dark_moose','AT','pawn',1,'','caro_kann',707,48,15,0.93),
('happyowl350','IN','rook',null,'','',1477,209,22,1.41),
('Sascha90','DE','queen',2,'','',1682,182,280,0.66),
('noah12','DE','',0,'','slav',1592,265,170,1.19),
('ida.matt301','DE','king',2,'','pirc',1008,353,27,0.76),
('Sebastianplays1998','DE','bishop',null,'','',1063,390,53,0.86),
('Pawe1987','PL','queen',3,'Lieber angreifen als verteidigen.','scotch',1373,239,28,0.83),
('pioe55','PL','',4,'','',891,231,136,1.27),
('QueenGirl1979','CH','',null,'','',952,138,237,1.43),
('Matthias','DE','',3,'Ich opfere gern mal was.','',1775,298,58,1.42),
('Elio224','DE','rook',null,'','english',543,259,13,0.91),
('Schach77','DE','pawn',4,'','',1365,55,286,1.32),
('grumpy_koala','DE','queen',5,'','dutch',509,50,48,1.43),
('uwe_matt','DE','',2,'','',890,250,173,0.99),
('Horse38','DE','bishop',5,'Endspiele sind mein Ding.','',991,169,595,0.88),
('thomas_33',null,'',1,'','qgd',1139,326,44,0.88),
('Kyle','US','knight',2,'','',1416,190,25,1.41),
('mario.33','DE','',3,'','two_knights',1192,352,88,0.93),
('dark_tiger66','DE','',null,'Mein Ziel: 1500!','kings_gambit',1274,363,217,1.32),
('Kevin76','DE','queen',1,'','',1287,409,312,1.3),
('agnieszka-2009','PL','rook',5,'Spiele meist abends ein paar Blitzpartien.','',1220,219,54,0.75),
('RookGirl1970','DE','queen',4,'','dutch',1366,175,59,1.03),
('sonnenblume44','NL','pawn',3,'','scandinavian',850,419,21,0.66),
('Max47','DE','rook',0,'','',950,203,180,0.75),
('megan','US','knight',0,'','',1216,171,70,0.95),
('lazywolf1976','DE','bishop',2,'','nimzo',1282,307,77,0.75),
('Selin-Sommer','DE','',1,'Nur zum Spaß hier :)','',1290,265,295,0.69),
('kartoffelkönig180','PL','bishop',4,'','',1355,347,227,1.36),
('Sabine_Fischer','DE','',3,'','',1410,348,154,1.01),
('Kuba','PL','queen',null,'','petrov',1044,273,129,0.66),
('Silke.1967','DE','',4,'Fernschach-Fan, aber Blitz macht süchtig.','petrov',594,169,137,0.75),
('carina.V','DE','knight',1,'','french',1426,24,17,1.06),
('Hugo33','ES','pawn',3,'','dragon',1344,373,222,0.93),
('schlauerFuchs_113','DE','king',null,'','grunfeld',1095,316,84,1.09),
('ben91','DE','rook',4,'','',1050,261,99,0.69),
('Luca','DE','bishop',1,'','',1143,172,117,0.81),
('noah85','DE','',3,'','italian',1086,229,26,0.78),
('liviy154','CH','knight',null,'','',400,190,13,0.66),
('Wolfgae44','DE','knight',2,'','najdorf',912,159,10,1.33),
('xXVanessaXx',null,'king',2,'Lerne gerade die Sizilianische.','ruy_lopez',1488,264,65,0.79),
('Mats_1975','DE','pawn',1,'Mein Ziel: 1500!','',1279,209,15,1.26),
('Livio_Huber','CH','',0,'Endspiele sind mein Ding.','pirc',750,205,17,0.86),
('BulletHunter65','GB','',0,'','dragon',865,390,45,0.77),
('Vincentblitz99','DE','',2,'','najdorf',1569,389,22,1.35),
('marvin54','DE','',5,'Trainiere für mein erstes Turnier.','',931,359,22,0.92),
('kevin.M','DE','',4,'Ich opfere gern mal was.','',535,165,40,1.16),
('lini5','DE','knight',2,'','',977,129,181,1.1),
('CheckWizard','AT','',1,'Endspiele sind mein Ding.','',1814,334,55,0.71),
('LukasHaas','AT','bishop',4,'','',682,156,66,0.79),
('Hugy16','ES','queen',0,'','slav',1123,199,63,1.18),
('Ralf1979','DE','knight',3,'','',921,173,35,1.42),
('xXNicole44Xx','DE','bishop',5,'','',741,400,331,1.05),
('Lucas_65','FR','queen',4,'Bin oft in der Mittagspause online.','',670,245,50,1.35),
('gianschach22','CH','queen',0,'Lerne gerade die Sizilianische.','',1342,130,198,0.72),
('Schachliebe','DE','bishop',3,'Lerne gerade die Sizilianische.','',893,77,242,0.84),
('Oliverchess769','DE','',null,'Ich opfere gern mal was.','',1337,158,9,1.01),
('flinkeMaus269','US','king',0,'','',1268,280,150,1.39),
('antoine43','FR','pawn',1,'','nimzo',840,409,16,0.83),
('Tereza.25','CZ','queen',2,'','pirc',975,291,17,1.23),
('Lukaso77','AT','bishop',null,'','',432,214,18,0.69),
('leon.schach1992','DE','king',0,'','',1636,42,15,0.7),
('Lorenzo_1995','IT','king',2,'','scandinavian',1685,87,151,1.31),
('sleepy_shark33','IT','knight',1,'Trainiere für mein erstes Turnier.','pirc',988,17,98,1.15),
('blauerIgel28','DE','',1,'','',1101,82,174,1.17),
('FianchettoLord','DE','queen',3,'','queens_gambit',1148,402,102,1.04),
('spätzle22','AT','queen',3,'','',734,87,10,1.05),
('Seli55','TR','pawn',2,'gg wp','',1465,388,12,0.83),
('holgerbauer','DE','queen',3,'','petrov',1440,220,10,1.08),
('juliane','DE','pawn',2,'','',958,239,172,1.28),
('theo','DE','',4,'','sicilian',1171,125,154,0.69),
('fritz90','DE','',null,'','pirc',1420,304,15,1.18),
('happy_owl',null,'',1,'','najdorf',1077,339,299,1.18),
('Franziska_plays',null,'king',3,'Turm auf die siebte!','',722,385,125,1.19),
('nordlicht782','DE','bishop',5,'','',1352,401,144,1.23),
('chloy216','FR','pawn',4,'','two_knights',1032,70,18,0.86),
('holgerroth','DE','pawn',2,'','',1117,5,64,0.93),
('ryay','US','',0,'','two_knights',1066,358,107,1.15),
('Nina-71','CH','rook',2,'','sicilian',754,187,24,0.75),
('Kai452',null,'',3,'','petrov',826,235,70,0.74),
('schlauerFuchs_1997','CH','king',2,'','',1429,375,13,0.67),
('LivioB','CH','rook',0,'Ich opfere gern mal was.','',1658,392,565,1.2),
('philipp','DE','bishop',0,'','',1332,261,90,0.77),
('Katharina36','AT','rook',5,'Nur zum Spaß hier :)','',642,6,132,1.27),
('Lucie_chess1972','CZ','pawn',1,'','',1302,62,247,0.98),
('timo_cr','DE','rook',1,'','',846,397,31,1.14),
('Volker','DE','',4,'','scandinavian',1178,334,43,1.05),
('diego-19','ES','',null,'','caro_kann',1495,177,170,0.76),
('EndgameBoy22',null,'bishop',1,'Wieder eingestiegen nach 15 Jahren Pause.','french',1382,196,185,0.83),
('lea_2011','DE','queen',0,'','',1285,420,431,0.91),
('Franziska_chess55','DE','pawn',5,'Ich opfere gern mal was.','',993,56,92,1.36),
('theTim74','DE','',0,'','',947,314,133,0.91),
('CheckLover66','DE','king',5,'','',1082,204,35,1.42),
('Stefanie.66','DE','',1,'','nimzo',1676,369,75,0.95),
('schnellerFuchs','DE','knight',0,'','kings_gambit',817,181,15,1.32),
('Kai94','DE','king',0,'Playing for fun.','slav',1359,392,190,1.38),
('Endspielfreund72','DE','',null,'','dutch',1341,251,26,1.24),
('QueenMaster34',null,'bishop',null,'','najdorf',738,305,14,0.87),
('Ali91','TR','pawn',0,'Bin oft in der Mittagspause online.','',1152,267,82,0.91),
('baris49','TR','',2,'Spiele meist abends ein paar Blitzpartien.','',752,233,45,1.13),
('QueenBoy716','DE','pawn',1,'','',1678,92,41,1.39),
('Chao','GB','knight',3,'','kings_indian',1496,369,141,1.14),
('marcel78','DE','rook',3,'Kaffee + Schach = perfekt','najdorf',1325,272,50,0.86),
('Emio','DE','',2,'','',1602,100,13,1.34),
('lorenzo38','IT','',null,'','',1034,274,213,1.35),
('chloéo3','FR','queen',5,'','',906,59,179,1.23),
('Hannes74',null,'queen',4,'','',1413,224,31,1.13),
('krzy423','PL','bishop',5,'','',1370,195,42,1.36),
('frank-Z','DE','queen',2,'','petrov',1443,161,40,0.66),
('radler','DE','',3,'','',1672,123,153,0.71),
('jan35','DE','rook',null,'','',884,399,51,1.14),
('crazyshark','GB','pawn',null,'','reti',1269,202,77,0.95),
('vincenti','DE','',5,'','',1555,322,68,1.36),
('Joshi1996',null,'',null,'','sicilian',1504,293,189,0.87),
('QueenMaster',null,'pawn',1,'','kings_indian',1250,64,37,0.72),
('konstantin','DE','queen',4,'Still learning, be nice :)','',1157,159,171,1.2),
('laramatt597',null,'king',4,'','',877,273,51,1.43),
('Finn.1970','DE','',5,'','',798,167,13,0.9),
('valenti','AT','',null,'','english',1554,209,11,0.93),
('Taras-schach','UA','bishop',5,'Trainiere für mein erstes Turnier.','',400,142,386,1.04),
('johannes','AT','king',3,'Nur zum Spaß hier :)','petrov',1147,404,115,0.82),
('großerElch','DE','knight',1,'','sicilian',975,177,13,0.93),
('ste66','DE','bishop',2,'','',1322,396,173,1.33),
('sar','AT','knight',3,'','',1373,378,37,0.73),
('itzNicole2008','DE','pawn',null,'','',553,287,42,0.97),
('carsten_33','DE','bishop',null,'Hobby-Spieler seit 2019.','',846,239,24,1.07),
('Florian60','DE','knight',0,'','',1243,308,187,1.3),
('Läuferheld66','DE','',null,'','',1240,364,92,1.37),
('wilderWolf35',null,'queen',5,'Fernschach-Fan, aber Blitz macht süchtig.','',1151,350,321,1.01),
('volkerB','DE','bishop',1,'','',1169,133,255,1.27),
('QueenBoy1984','DE','bishop',5,'','kings_indian',1273,88,519,1.32),
('xXLina66Xx','DE','pawn',null,'','scandinavian',1178,225,69,1.12),
('RookLord',null,'pawn',2,'Kaffee + Schach = perfekt','',719,229,54,0.75),
('jani','DE','',1,'','french',1069,233,146,1.42),
('LukasW','AT','knight',5,'','',762,57,153,0.79),
('jürgenkrause','DE','queen',2,'','pirc',1092,139,122,1.38),
('Manon91','FR','rook',3,'','',1363,174,32,0.81),
('Semi62','NL','king',null,'','italian',1277,401,15,1.2),
('pawele99','PL','',1,'','',1939,304,337,1.43),
('matchbox','FR','',null,'','dutch',1157,65,162,1.01),
('itzBrandon83','US','rook',2,'','',1232,365,66,1.09),
('CastleLord66','DE','',2,'','',876,230,146,1.41),
('BlitzHunter2009','DE','',3,'Spiele meist abends ein paar Blitzpartien.','',943,185,42,0.65),
('leiserLuchs1974','US','knight',1,'Vereinsspieler, aber online eher locker.','',729,345,76,0.88),
('käsebrot1983','FR','',3,'','',773,84,23,0.88),
('frozenbear66','DE','knight',0,'','',1261,183,30,0.74),
('Königfreund93',null,'',5,'Lerne gerade die Sizilianische.','',1394,297,248,1.08),
('Giulia-38','IT','pawn',3,'','',704,401,135,0.81),
('olena','UA','',2,'','',571,341,17,0.93),
('crazyowl88','AT','knight',2,'','',1491,6,289,0.81),
('nordlicht','DE','rook',4,'','',596,161,86,1.4),
('zimtschnecke99','GB','rook',4,'','qgd',1237,92,45,0.83),
('blauerIgel1999','DE','',1,'','',1251,364,147,0.95),
('schlauerFuchs','DE','bishop',2,'Endspiele sind mein Ding.','',499,337,201,1.33),
('swiftmoose','ES','queen',4,'Lieber angreifen als verteidigen.','',1050,158,33,0.93),
('Ola.99','PL','',1,'Trainiere für mein erstes Turnier.','',1388,322,74,0.76),
('müderHase500',null,'bishop',0,'','petrov',734,316,44,1.38),
('lena67',null,'',1,'Bin oft in der Mittagspause online.','two_knights',1127,383,140,1.35),
('beny',null,'',3,'Still learning, be nice :)','',586,86,100,1.39),
('PawnGirl26',null,'',1,'','',1230,107,10,0.65),
('dark_tiger2006','DE','',null,'gg wp','ruy_lopez',1185,160,52,1.28),
('kai10','DE','',0,'','',1241,142,67,0.96),
('LauraLehmann','DE','king',1,'','two_knights',832,161,16,1.36),
('morgenmuffel1984','DE','rook',1,'','',1165,152,320,1.32),
('reto-11','CH','pawn',3,'','',670,48,41,1.32),
('PinNinja','DE','rook',null,'Schach mit meinem Sohn angefangen.','petrov',826,399,100,0.73),
('flinkeMaus47','DE','',null,'','',1051,231,20,0.9),
('itzFrank99','DE','',0,'','',771,358,28,1.34),
('Frank','DE','',null,'Schach mit meinem Sohn angefangen.','',1359,51,17,0.85),
('Emile22','DE','',3,'','',765,136,55,0.65),
('Schachkönig356','DE','bishop',4,'','',1202,153,34,0.92),
('luckyowl','CZ','rook',5,'Trainiere für mein erstes Turnier.','',606,125,10,1.26),
('benediktF',null,'queen',1,'Ich opfere gern mal was.','',1339,262,140,1.08),
('regenbogen156','DE','pawn',1,'','',516,346,141,1.4),
('Zugzwang','CH','',3,'Nur zum Spaß hier :)','',1616,109,605,1.27),
('ForkGirl656','DE','',5,'','',1061,397,285,0.72),
('Vanessa-chess','DE','bishop',0,'','',538,247,33,0.71),
('silentpanda116',null,'king',0,'','grunfeld',595,109,31,1.4),
('Schachfuchs1974','PL','rook',4,'','',1640,80,81,1.09),
('LucaW','DE','',1,'Nur zum Spaß hier :)','slav',519,14,52,1.37),
('Peter','DE','queen',null,'','london',1288,278,32,0.79),
('Springerliebe','AT','rook',2,'','caro_kann',526,187,161,0.99),
('giulia_63',null,'knight',4,'Schach mit meinem Sohn angefangen.','najdorf',1272,57,8,1.05),
('marta.spielt',null,'knight',4,'','',679,19,32,0.75),
('ananya.86','IN','bishop',4,'','',964,116,86,0.99),
('dimitris.33','GR','king',2,'','qgd',1233,216,148,1.09),
('Sven_1975','DE','bishop',0,'','',1018,315,121,1.06),
('lara_64','CH','knight',null,'','queens_gambit',1413,368,50,0.98),
('CheckHunter293','AT','rook',4,'Hobby-Spieler seit 2019.','',1229,70,98,1.05),
('Hugo-582','ES','queen',4,'','',1301,318,270,1.41),
('fritz873','DE','',4,'','',1337,84,33,1.22),
('itznoah1977','CH','',3,'','',717,195,60,1.05),
('Henrik.Jung','DE','',0,'','',1583,177,57,0.96),
('Jens_Vogt','DE','knight',0,'','ruy_lopez',1236,112,95,1.02),
('xXSimonXx','DE','knight',0,'','',1010,9,36,1.27),
('QueenWizard55',null,'bishop',4,'','',1684,117,67,0.83),
('BulletHunter1991','DE','bishop',1,'','',954,171,68,0.72),
('simon39','DE','',5,'','',1159,347,318,0.73),
('Hannah.Lang',null,'knight',2,'','qgd',671,284,37,0.88),
('erik22','SE','',3,'','queens_gambit',1329,185,54,0.98),
('Pablo1966','ES','rook',3,'','',1514,100,233,0.81),
('kartoffelkönig1980','DE','bishop',5,'','',1450,299,41,1.09),
('itzValentin316','AT','pawn',3,'','english',1606,183,9,1.07),
('Stefanieplays1996','DE','',1,'','',894,290,94,1.23),
('fleißigerBiber',null,'pawn',1,'','vienna',1258,170,9,1.4),
('StefanH','DE','',1,'','',994,207,49,1.39),
('darkowl2003','AT','pawn',2,'','kings_gambit',727,161,139,0.91),
('Felix-Brandt','DE','',4,'Hobby-Spieler seit 2019.','caro_kann',807,158,42,0.92),
('gian99',null,'knight',5,'','nimzo',1126,16,39,1.17),
('itzmarkus93','DE','pawn',0,'','',897,329,94,0.96),
('Holger196','DE','king',5,'Schach mit meinem Sohn angefangen.','',700,127,13,1.06),
('theSergio33','ES','king',1,'','',1109,64,23,1.09),
('Lars_1974','DE','king',3,'','sicilian',1104,350,33,0.65),
('itzmarco67','DE','knight',5,'','scotch',400,192,61,0.79),
('saltypanda66','DE','king',4,'Playing for fun.','',725,29,9,0.75),
('klaus_köhler','DE','knight',0,'Endspiele sind mein Ding.','',1166,382,19,0.66),
('dark_tiger',null,'knight',0,'Love tactics.','',1009,85,23,0.83),
('darkmoose2002','DE','',0,'Spiele meist abends ein paar Blitzpartien.','',400,315,36,1.23),
('thelivio','CH','',5,'Spiele meist abends ein paar Blitzpartien.','',1095,235,117,0.91),
('KnightBoy903','PL','queen',null,'Ich opfere gern mal was.','',1251,266,234,0.71),
('terezao877','CZ','',2,'','',1194,23,63,0.95),
('Dimitris65','GR','king',5,'Lieber angreifen als verteidigen.','kings_gambit',1213,304,349,1.12),
('Hugy197',null,'',3,'','vienna',1251,269,56,1.42),
('Gabelfuchs94','DE','king',null,'','',916,270,182,1.37),
('nina_1999','CH','queen',null,'','slav',1228,219,158,1.32),
('Ben-88','DE','bishop',4,'','caro_kann',1660,142,255,1.12),
('Louisschach','FR','king',0,'','',790,227,25,0.85),
('Dominik98','DE','knight',1,'Endspiele sind mein Ding.','',1157,11,239,0.79),
('Pet903',null,'pawn',5,'Love tactics.','',1729,390,133,1.07),
('Malte-77','DE','',4,'','',955,328,152,0.86),
('lukas.B','AT','',null,'','kings_gambit',861,325,35,1.42),
('Claudia883',null,'',3,'','',1400,240,108,1.29),
('mrDaniel41','DE','bishop',4,'Ich opfere gern mal was.','vienna',1024,31,49,0.98),
('onuo','TR','',null,'','',777,347,216,1.01),
('katharina_2005','AT','bishop',2,'','',1335,31,81,1.42),
('brandon_280','US','bishop',5,'','reti',783,326,76,0.96),
('Fesselungliebe888',null,'',5,'','',675,45,214,0.96),
('Ondrej_9','CZ','rook',3,'','',1106,158,113,0.69)    ) as v(u, c, a, col, b, o, base, d, g, t);
  end if;
end $$;

-- ---------------------------------------------------------------- Hilfen
-- Bot-Gegner von „mir“ in dieser Partie (null = kein Bot).
create or replace function public._bot_opponent(g public.games, me uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select case
    when me = g.white_id and public._is_bot(g.black_id) then g.black_id
    when me = g.black_id and public._is_bot(g.white_id) then g.white_id
  end;
$$;
revoke all on function public._bot_opponent(public.games, uuid) from public, anon, authenticated;

-- Infos für die App: Spielt ein Bot gegen mich? (Wertung für die Spielstärke,
-- Tempo = eher schneller oder langsamer Spieler, Lieblingseröffnung.)
create or replace function public.bot_info(p_game uuid)
returns table (bot_id uuid, rating integer, tempo real, opening text)
language plpgsql stable security definer set search_path = public as $$
declare g public.games; b uuid;
begin
  select * into g from games where id = p_game;
  if g.id is null then return; end if;
  b := public._bot_opponent(g, auth.uid());
  if b is null then return; end if;
  return query
    select b, coalesce(round(pr.rating)::int, p.rating), bp.tempo, p.favorite_opening
      from profiles p join bot_players bp on bp.player_id = p.id
      left join player_ratings pr on pr.player_id = p.id
           and pr.speed = public._game_speed(g.initial_ms, g.increment_ms)
     where p.id = b;
end $$;

-- Wartende Herausforderung von mir mit einem Bot füllen (sonst unverändert).
-- Offen (ohne Einladung): nach wait_seconds ein Bot mit ähnlicher Wertung.
-- Einladung an einen Bot (z. B. Revanche): 7 von 10 nehmen nach 3–8 s an.
create or replace function public.bot_fill(p_game uuid)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; s public.bot_settings; me uuid := auth.uid(); sp text;
        my_r float8; b uuid; h integer;
begin
  select * into s from bot_settings where id = 1;
  select * into g from games where id = p_game for update;
  if g.id is null or g.status <> 'waiting' or g.created_by is distinct from me
     or s.enabled is not true or g.initial_ms >= 86400000 or g.arena_id is not null then
    return g;
  end if;
  if g.invited_id is not null then
    if not public._is_bot(g.invited_id) then return g; end if;
    h := abs(hashtext(g.id::text));
    if h % 10 >= 7 or now() - g.created_at < make_interval(secs => 3 + h % 6) then return g; end if;
    b := g.invited_id;
  else
    if now() - g.created_at < make_interval(secs => s.wait_seconds) then return g; end if;
    sp := public._game_speed(g.initial_ms, g.increment_ms);
    select pr.rating into my_r from player_ratings pr where pr.player_id = me and pr.speed = sp;
    if my_r is null then
      select case skill when 'beginner' then 800 when 'advanced' then 1600 else 1200 end
        into my_r from profiles where id = me;
    end if;
    select bp.player_id into b
      from bot_players bp join player_ratings pr on pr.player_id = bp.player_id and pr.speed = sp
     where bp.active
       and not exists (select 1 from games x where x.status = 'active'
                         and bp.player_id in (x.white_id, x.black_id)
                         and x.last_move_at > now() - interval '2 hours')
       and not exists (select 1 from games y where y.status = 'finished'
                         and y.ended_at > now() - interval '30 minutes'
                         and bp.player_id in (y.white_id, y.black_id)
                         and me in (y.white_id, y.black_id))
     order by abs(pr.rating - coalesce(my_r, 1200)) + random() * 140
     limit 1;
    if b is null then return g; end if;
  end if;
  update games set
      white_id = coalesce(white_id, b),
      black_id = coalesce(black_id, b),
      status = 'active',
      rated = case when invited_id is null then s.rated else rated and s.rated end,
      last_move_at = now()
    where id = p_game returning * into g;
  update profiles set last_seen = now() where id = b;
  return g;
end $$;

-- Zug des Bots (von der App der Gegnerin berechnet). Wie play_move, aber für
-- den Bot. Verbrauchte Zeit = geplante Bedenkzeit (höchstens die echte Zeit),
-- damit der Bot nicht verliert, wenn die App kurz zu war.
create or replace function public.bot_move(p_game uuid, p_uci text, p_ply integer,
    p_think_ms integer default 1000, p_end_result text default null, p_end_reason text default null)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid(); n integer; white_to_move boolean; mover uuid;
        spent integer; left_ms integer; pos public.cv_pos; np public.cv_pos;
begin
  if p_uci !~ '^[a-h][1-8][a-h][1-8][qrbn]?$' then raise exception 'Ungültiger Zug'; end if;
  select * into g from games where id = p_game for update;
  if g.id is null or g.status <> 'active' then raise exception 'Partie läuft nicht'; end if;
  n := coalesce(array_length(g.moves, 1), 0);
  if p_ply <> n + 1 then raise exception 'Falsche Zugnummer'; end if;
  white_to_move := n % 2 = 0;
  mover := case when white_to_move then g.white_id else g.black_id end;
  if mover is distinct from public._bot_opponent(g, me) then raise exception 'Nicht am Zug'; end if;
  pos := public._cv_game_pos(g);
  if not (p_uci = any (public._cv_legal(pos))) then raise exception 'Ungültiger Zug'; end if;
  spent := case when n < 2 then 0
                else least((extract(epoch from (now() - g.last_move_at)) * 1000)::int,
                           greatest(100, coalesce(p_think_ms, 1000))) end;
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
  update profiles set last_seen = now() where id = mover;
  if cardinality(public._cv_legal(np)) = 0 then
    if public._cv_in_check(np) then
      return public._finish(p_game, case when white_to_move then '1-0' else '0-1' end, 'checkmate');
    end if;
    return public._finish(p_game, '1/2-1/2', 'stalemate');
  end if;
  if p_end_result = '1/2-1/2' and p_end_reason in ('repetition', 'fiftyMoves', 'insufficientMaterial') then
    return public._finish(p_game, '1/2-1/2', p_end_reason);
  end if;
  return g;
end $$;

-- Bot gibt auf.
create or replace function public.bot_resign(p_game uuid)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; b uuid;
begin
  select * into g from games where id = p_game;
  b := public._bot_opponent(g, auth.uid());
  if b is null then raise exception 'Nicht deine Partie'; end if;
  if g.status <> 'active' then return g; end if;
  return public._finish(p_game, case when b = g.white_id then '0-1' else '1-0' end, 'resign');
end $$;

-- Bot antwortet auf mein Remis-Angebot.
create or replace function public.bot_answer_draw(p_game uuid, p_accept boolean)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid();
begin
  select * into g from games where id = p_game for update;
  if public._bot_opponent(g, me) is null then raise exception 'Nicht deine Partie'; end if;
  if g.status <> 'active' or g.draw_offer is distinct from me then return g; end if;
  update games set draw_offer = null where id = p_game returning * into g;
  if p_accept then return public._finish(p_game, '1/2-1/2', 'agreement'); end if;
  return g;
end $$;

-- Kurznachricht des Bots („Viel Glück!“, „Gut gespielt!“ …).
create or replace function public.bot_emote(p_game uuid, p_code integer)
returns public.game_emotes language plpgsql security definer set search_path = public as $$
declare g public.games; b uuid; e public.game_emotes;
begin
  if p_code not between 0 and 5 then raise exception 'Unbekannte Nachricht'; end if;
  select * into g from games where id = p_game;
  b := public._bot_opponent(g, auth.uid());
  if b is null then raise exception 'Nicht deine Partie'; end if;
  if g.status not in ('active', 'finished') or g.ended_at < now() - interval '10 minutes' then
    raise exception 'Partie läuft nicht';
  end if;
  if exists (select 1 from game_emotes where game_id = p_game and player_id = b
               and sent_at > now() - interval '3 seconds') then
    raise exception 'Bitte kurz warten';
  end if;
  insert into game_emotes (game_id, player_id, code) values (p_game, b, p_code) returning * into e;
  return e;
end $$;

-- Meine Zeit ist abgelaufen (oder ich fange nicht an): Der Bot „meldet“ es.
create or replace function public.bot_claim_timeout(p_game uuid)
returns public.games language plpgsql security definer set search_path = public as $$
declare g public.games; me uuid := auth.uid(); n integer; white_to_move boolean; left_ms bigint;
begin
  select * into g from games where id = p_game;
  if public._bot_opponent(g, me) is null then raise exception 'Nicht deine Partie'; end if;
  if g.status <> 'active' then return g; end if;
  n := coalesce(array_length(g.moves, 1), 0);
  white_to_move := n % 2 = 0;
  if (white_to_move and me <> g.white_id) or (not white_to_move and me <> g.black_id) then
    return g; -- Bot ist am Zug
  end if;
  if n < 2 then
    if now() - g.last_move_at > interval '60 seconds' then
      update games set status = 'aborted', reason = 'no_start', ended_at = now()
        where id = p_game returning * into g;
    end if;
    return g;
  end if;
  left_ms := (case when white_to_move then g.white_ms else g.black_ms end)
             - (extract(epoch from (now() - g.last_move_at)) * 1000)::bigint;
  if left_ms > 0 then return g; end if;
  return public._finish(p_game, case when white_to_move then '0-1' else '1-0' end, 'timeout');
end $$;

-- claim_timeout wie in 007, aber ein Bot am Zug „denkt noch“: Er verliert
-- nicht auf Zeit, nur weil die App der Gegnerin zu war.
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
  if public._is_bot(case when white_to_move then g.white_id else g.black_id end) then
    return g;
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

-- ---------------------------------------------------------------- Besitzer-Schalter
create or replace function public.admin_bot_settings()
returns table (enabled boolean, wait_seconds integer, rated boolean, bots integer)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'Nur der Besitzer.' using errcode = '42501';
  end if;
  return query select s.enabled, s.wait_seconds, s.rated,
                      (select count(*)::int from bot_players where active)
                 from bot_settings s where s.id = 1;
end $$;

create or replace function public.admin_set_bot_settings(p_enabled boolean, p_wait integer, p_rated boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then
    raise exception 'Nur der Besitzer.' using errcode = '42501';
  end if;
  update bot_settings set enabled = p_enabled, wait_seconds = greatest(3, least(120, p_wait)),
                          rated = p_rated, updated_at = now()
   where id = 1;
end $$;

-- ---------------------------------------------------------------- Rechte
revoke all on function public.bot_info(uuid), public.bot_fill(uuid),
  public.bot_move(uuid, text, integer, integer, text, text), public.bot_resign(uuid),
  public.bot_answer_draw(uuid, boolean), public.bot_emote(uuid, integer),
  public.bot_claim_timeout(uuid), public.admin_bot_settings(),
  public.admin_set_bot_settings(boolean, integer, boolean) from public, anon;
grant execute on function public.bot_info(uuid), public.bot_fill(uuid),
  public.bot_move(uuid, text, integer, integer, text, text), public.bot_resign(uuid),
  public.bot_answer_draw(uuid, boolean), public.bot_emote(uuid, integer),
  public.bot_claim_timeout(uuid), public.admin_bot_settings(),
  public.admin_set_bot_settings(boolean, integer, boolean) to authenticated;

-- Kontrolle: Zeigt Anzahl Bots und Schalter.
select (select count(*) from public.bot_players) as bots, * from public.bot_settings;
