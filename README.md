# ChessRegent – Alpha 0.81.0

All-in-One-Schach-App (Flutter/Dart), Design „Royal Luxury“.

**Entwickelt von David Erdtmann.** © 2026 David Erdtmann. Alle Rechte vorbehalten.
Keine Open-Source-Software – Bedingungen siehe [LICENSE](LICENSE).



























































































## Turnier unter Freunden (Alpha 0.38.0)
- `supabase/015_friend_tournament.sql` nach 014 einmal ausführen: Tabellen `tournaments`, `tournament_players`, `tournament_pairings`, Spalte `games.tournament_id`, Trigger `games_tournament`, RPCs create/join/leave/cancel/start_tournament, tournament_play, tournament_forfeit, friend_tournaments.
- Paarungen: `roundRobinPairings` in online_api.dart = gleiche Regel wie im SQL (live geprüft).

## Spielerprofil (Alpha 0.37.0)
- `supabase/014_profile_more.sql` nach 013 einmal ausführen: Spalten `avatar`, `bio`, `favorite_opening` (mit Prüfungen) und Farbgrenze 0–5.
- Widgets in `lib/features/online/online_profile_widgets.dart` (OnlineAvatar, EditOnlineProfilePage, countryFlag).

## Rätsel-Rangliste (Alpha 0.36.0)
- `supabase/013_puzzle_ranking.sql` nach 012 einmal ausführen: Tabelle `puzzle_scores`, RPC `submit_puzzle_score` (Grenzen, alle 5 s, Rekorde sinken nie) und `puzzle_ranking`.



## Online-Statistik (Alpha 0.34.0)
- `supabase/012_rating_history.sql` nach 011 einmal ausführen: Spalten `white_rating/black_rating/white_change/black_change` in `games`, `_finish` schreibt sie mit.
- Seite `lib/features/online/online_stats_page.dart` (OnlineStats.compute, OnlineSpeed).

## Kurznachrichten (Alpha 0.33.0)
- `supabase/011_game_emotes.sql` nach 010 einmal ausführen: Tabelle `game_emotes` (Code 0–5), RPC `send_game_emote`, Realtime.

## Wochen-Rangliste (Alpha 0.32.0)
- `supabase/010_weekly.sql` nach 009 einmal ausführen: Funktion `weekly_ranking` (nur lesen), Index `games_ended`.
- Online-Abzeichen in `lib/features/achievements/achievements.dart` (BadgeGroup.online).

## Verlauf nachholen (Alpha 0.31.0)
- `lib/features/online/online_history.dart`: `saveOnlineGame`, `syncOnlineHistory` (aufgerufen von `OnlineAlerts.refresh`, wenn eine eigene Partie aus der Liste der laufenden verschwindet).
- Keine neue Datenbank-Datei.

## Clan-Verwaltung (Alpha 0.30.0)
- `supabase/009_clan_admin.sql` nach 008 einmal ausführen: RPCs `set_clan_role`, `kick_clan_member`, `transfer_clan`, `leave_clan` (Nachfolge), `update_clan`.
- App: `lib/features/online/clan_admin.dart` (ClanMemberMenu, EditClanPage).

## Hinweise (Alpha 0.29.0)
- `lib/features/online/online_alerts.dart`: `OnlineAlerts.instance` (zählt am Zug/Einladungen/Anfragen/Duelle, alle 30 s), `AlertBadge`, `AlertDot`. In Tests `OnlineAlerts.autoRefresh = false`.
- Keine neue Datenbank-Datei.

## Clan-Duelle (Alpha 0.28.0)
- `supabase/008_clan_duel.sql` nach 007 einmal ausführen: Spalten `arenas.clan_a/clan_b/duel_status`, `arena_players.clan_id`, RPCs `create_clan_duel`, `answer_clan_duel`, neue Fassungen von `create_arena`, `join_arena`, `arena_pair` (Clan gegen Clan).
- App: `lib/features/online/clan_duel_page.dart` (ClanDuelsPage, CreateClanDuelPage); Duell-Anzeige in `ArenaPage`.

## Fernschach (Alpha 0.27.0)
- `supabase/007_daily.sql` nach 006 einmal ausführen: Bedenkzeit bis 7 Tage, Trigger `games_daily_clock` (Uhr nach jedem Zug voll), `games_check_time` (erlaubte Zeiten), neue Fassungen von `claim_timeout` (Start-Frist = ganze Bedenkzeit) und `quick_match` (Fern-Herausforderungen 3 Tage findbar).
- Fernpartie = `initial_ms >= 86 400 000` (`OnlineGame.isDaily`).

## Zuschauen und Profile (Alpha 0.26.0)
- `supabase/006_watch.sql` nach 005 einmal ausführen: Leseregel „freunde zuschauen“ für laufende Partien, Indizes für Spielerpartien.
- App: `lib/features/online/online_social_page.dart` (LiveGamesPage, OnlinePlayerPage); Zuschauer-Modus in `OnlineGamePage`.

## Arena (Alpha 0.25.0)
- `supabase/005_arena.sql` nach 004 einmal ausführen: Tabellen `arenas`, `arena_players`, Spalte `games.arena_id`, RPCs `create_arena`, `join_arena`, `leave_arena`, `arena_pair`; `_finish` vergibt Arena-Punkte.
- App: `lib/features/online/arena_page.dart` (Liste, Erstellen, Arena mit Tabelle und automatischer Paarung).

## Remis und Revanche (Alpha 0.24.0)
- `supabase/004_draw_offer.sql` nach 003 einmal ausführen: Spalte `games.draw_offer`, RPCs `offer_draw`, `answer_draw`, `play_move` löscht offene Angebote.
- Online-Partien im Verlauf: `GameMode.online`, `GameSettings.opponentName`, ID `online-<Partie>`.

## Zugprüfung (Alpha 0.23.0)
- `supabase/003_move_check.sql` nach 002 einmal ausführen: Spalte `games.fen`, Regel-Funktionen `_cv_*` (nur intern), neues `play_move` mit Zugprüfung und Matt/Patt-Erkennung.

## Inhalte und App-Symbol (Alpha 0.22.0)
- Rätsel-Motive: `lib/features/puzzles/motifs.dart`, Einordnung aller Rätsel mit `dart run tool/classify_puzzles.dart assets/puzzles/puzzles.json`.
- App-Symbole neu erzeugen: `python tool/make_icons.py` (braucht Pillow).

## Chat und Schnellsuche (Alpha 0.21.0)
- `supabase/002_chat_matchmaking.sql` nach 001 einmal ausführen: Tabelle `messages` (RLS: nur Freunde/Clan), `report_message`, Spam-Bremse, `quick_match`.
- App: `lib/features/online/chat_page.dart`, `chat_filter.dart`; Lobby-Knopf „Gegner suchen“.

## Online (Alpha 0.20.0)
- Server: Supabase (Free). Datenbank-Bauplan `supabase/001_online.sql` einmal im SQL-Editor ausführen. In Supabase unter Authentication → Sign In / Providers „Allow anonymous sign-ins“ einschalten.
- Zugang liegt in `online.json` im Projektordner (steht in `.gitignore`, wird nie hochgeladen):
  `{"SUPABASE_URL": "https://….supabase.co", "SUPABASE_KEY": "sb_publishable_…"}` – nur der öffentliche Schlüssel, NIE der geheime (sb_secret).
- Start mit Online: `flutter run -d chrome --web-port 8080 --dart-define-from-file=online.json`. Ohne den Zusatz bleibt alles offline.
- Flüssiger (ab 0.86 empfohlen): `flutter run -d chrome --release --web-port 8080 --dart-define-from-file=online.json`. Der Entwicklermodus ohne `--release` ist im Browser deutlich langsamer. Gespeicherte Daten bleiben gleich (gleicher Port).
- Code: `lib/features/online/` (`online_api.dart` Schnittstelle + `FakeOnlineApi` für Tests, `supabase_api.dart`, `online_service.dart`, `online_hub_page.dart`, `online_game_page.dart`).
- Noch offen: Chat, Regelprüfung der Züge auf dem Server, E-Mail-Konto (Gast-Konto gehört zum Browser).

## Testrunde (Alpha 0.19.0)
- Alle Überläufe (RenderFlex overflow) auf Handybreite behoben, die ein automatischer Klick-Rundgang über alle Bereiche gefunden hat (Deutsch/dunkel und Englisch/hell).
- Bibliothek mit Banner „Eröffnung des Tages“ (`LibraryPage.openingOfToday`).

## Design-Update (Alpha 0.18.0)
- Neuer Hintergrund (`RoyalBackdrop` in `lib/core/widgets/royal_scaffold.dart`): Schachbrett-Ecken, auf breiten Bildschirmen blasse Goldfiguren links und rechts.
- `FeatureTile` mit Wasserzeichen-Symbol, `TileGrid` für 1–3 Spalten je nach Breite. Übersichtsseiten nutzen `kWideContentWidth` (980).
- Neue Bausteine in `lib/features/home/showcase_widgets.dart`: `HeroBanner`, `StatCell`, `MiniBoard`, `DailyPuzzleCard`, `TipOfTheDayCard`, `RecentGamesCard`.
- Startseite zweispaltig am PC, Spielen/Lernen mit Daten-Banner, Profil mit letzten Partien, Karriere-Start mit Titelweg.

## Wettkampfzentrum (Alpha 0.17.0) – Turniere, Erfolge, Online-Vorbereitung
- **Wettkampfzentrum** (Startseite oder Spielen → Turniere): Turnier wählen (Schweizer System, Rundenturnier, Arena), 4–12 Teilnehmer, Gegner leichter/gleich/stärker als deine Spielstärke. Tabelle mit Buchholz-Wertung, lokale **Bestenliste**.
- **Erfolge** (Wettkampfzentrum oder Profil): 20 Abzeichen mit Fortschrittsbalken, berechnet aus deinen Daten. Kein Kauf möglich (kein Pay-to-win).
- **Tagesziele**: 1 Partie, 3 Rätsel, 1 Lektion oder Tagesrätsel. Serie zählt die Tage, an denen alles erledigt war.
- **Online (bald)**: Vorschau für Online spielen, Clans, Freunde, Chat, globale Rangliste. Datenmodell in `lib/features/online/online_models.dart` (OnlineBackend + OfflineBackend). Clan-Entwurf nur lokal (`chessverse.online.v1`).
- **Konzept**: `docs/online-plan.md` (Supabase Free-Plan, Tabellen, Sicherheit, Datenschutz, nächste Schritte). Kein Konto angelegt, keine Kosten, keine Zugangsdaten im Code.
- Speicher: `chessverse.competition.v1`. Tests: `test/competition_test.dart`.

## Karrieremodus (Alpha 0.16.0) – offline
- **Karriere** (Tab unten oder Startseite): Spieler erstellen, Start als Amateur mit Wertung 800.
- **Turniere**: 10 pro Saison (eine Woche je Turnier, jedes einmal pro Saison). Verein → Stadt → Region → National → International → Weltelite. Anmeldung braucht Karriere-Wertung, Startgeld und Energie.
- **Formate**: Schweizer System, Rundenturnier (jeder gegen jeden), Arena (Siegesserie zählt doppelt). Gemeinsamer Turnier-Kern in `lib/features/tournament/`.
- **Gegner**: 40 erfundene Spieler (650–2650) mit Charakter. Die Computer-Stufe richtet sich nach ihrer Wertung. Ihre Partien untereinander werden nach Elo-Wahrscheinlichkeit ausgewürfelt.
- **Rivalen, Sponsoren, Weltrangliste, Schlagzeilen, Bilanz**. Alle Namen, Firmen und Taler sind erfunden bzw. virtuell.
- **Titel**: CV-Vereinsspieler (1000), CV-Regionalmeister (1300), CV-Nationalmeister (1600), CV-Internationaler Meister (1950), CV-Großmeister (2300), CV-Weltmeister (Sieg im Weltfinale). Keine FIDE-Titel.
- Turnierpartien zählen auch für deine ChessRegent-Wertung und den Verlauf. Zurücknehmen ist dort aus. Wer die Partie verlässt, kann sie neu starten.
- Speicher: `chessverse.career.v1`. Tests: `test/career_test.dart`.

## Lernplattform, Etappe 4 (Alpha 0.15.0) – Schachbibliothek
- **Bibliothek** (Lernen → Bibliothek oder Startseite → Schachbibliothek).
- **Eröffnungslexikon**: 31 Eröffnungen (offene, halboffene, geschlossene, indische, Flanke) mit ECO-Code, Idee und Brett zum Nachspielen. Suche nach Name, ECO oder Zügen. Knöpfe: „Ab hier gegen den Computer“, „Analysieren“, „Zu meinem Repertoire“.
- **Schachbegriffe**: 52 Begriffe (Regeln, Taktik, Strategie, Endspiel, Allgemein).
- **Klassische Partien**: Seekadettenmatt 1750, Unsterbliche 1851, Immergrüne 1852, Opernpartie 1858, Réti–Tartakower 1910, Lasker–Thomas 1912, Levitsky–Marshall 1912 (Goldmünzen), Byrne–Fischer 1956 (Partie des Jahrhunderts). Jede Zugfolge wird im Test geprüft.
- **Mein Repertoire**: Zugfolgen als Weiß oder Schwarz, aus dem Lexikon oder selbst eingegeben (deutsche oder englische Buchstaben).
- **Favoriten und Notizen**: Stern bei Eröffnungen, Partien, Repertoire und eigenen Partien (Partie ansehen). Notizen speichern beim Tippen.
- Code: `lib/features/library/`. Speicher: `chessverse.library.v1`. Tests: `test/library_test.dart`.

## Lernplattform, Etappe 3 (Alpha 0.14.0) – Trainer, Chess DNA, Second Chance, What If
- **Persönlicher Trainer** (Lernen → Persönlicher Trainer): 3 Trainer-Persönlichkeiten (Leo freundlich, Vera streng, Bruno locker), Tagesplan (Partie, Rätsel, Lektion, Analyse) und Wochenziele. Alles regelbasiert aus deinen eigenen Daten, keine KI im Netz.
- **Ziel** wählbar, der Trainer schlägt eine passende Computer-Stufe vor.
- **Chess DNA** (Startseite oder Trainer): Genauigkeit, Eröffnung, Mittelspiel, Endspiel, Taktik, Angriffslust, Sicherheit, dazu ein Spielstil und die häufigste Fehlerart.
- **Second Chance**: Verlorene, analysierte Partien starten kurz vor dem größten Fehler. Du spielst gegen den Computer weiter, mit Tipp.
- **What If** (Analyse → Abzweig-Symbol): Ab jeder Stellung andere Züge ausprobieren, mit Bewertung und Zurück.
- Code: `lib/features/coach/`. Speicher: `chessverse.coach.v1`. Tests: `test/coach_test.dart`.

## Lernplattform, Etappe 2 (Alpha 0.13.0) – Schachakademie und neue Wertung
- **Schachakademie** (Lernen → Schachakademie oder Startseite): 3 Lernpfade (Anfänger, Aufsteiger, Fortgeschritten), 9 Kurse, 27 Lektionen zu Regeln, Mattbildern, Eröffnung, Taktik, Mittelspiel und Endspiel.
- **Lektionen** bestehen aus Erklärungen (mit Brett), Aufgaben am Brett (mit Tipp und Lösung) und Quizfragen.
- **Einstufungstest** (8 Aufgaben) empfiehlt den passenden Lernpfad.
- **Prüfungen** ohne Tipps, bestanden ab 80 %. Dann gibt es ein **App-Zertifikat** (deutlich gekennzeichnet: kein offizieller Schachtitel).
- **Wiederholen**: Schwache Themen (unter 75 % richtig, aus Akademie und Rätseln) mit passenden Lektionen und Rätseln.
- Inhalte: `lib/features/academy/academy_content.dart` (eigene Texte und Stellungen, jede Stellung wird in `test/academy_test.dart` geprüft). Speicher: `chessverse.academy.v1`.
- **Neue ChessRegent-Wertung** (Wunsch aus dem Test): Start bei 0. Am Anfang gibt es doppeltes Plus und nur ein Viertel Minus, ab 1000 Punkten normal, danach wird Plus kleiner. Siege gegen starke Stufen bringen mehr, gegen zu schwache wenig. Nach der Analyse kommt ein Bonus dazu (Genauigkeit ab 70/80/90 %: +2/+5/+8, dazu +1 je 3 beste Züge, max. +6). Die Wertung fällt nie unter 0. Alte Partien werden beim ersten Start automatisch nachgerechnet. Intern läuft die Elo-Schätzung weiter (Statistik-Seite).

## Lernplattform, Etappe 1 (Alpha 0.12.0) – Rätsel und Taktik
- **Rätsel-Übersicht** (Lernen → Taktikrätsel): Rätselwertung, gelöste Rätsel, Quote, beste Wertung, beste Serie, Tagesrätsel in Folge.
- **Tagesrätsel** (auch auf der Startseite): jeden Tag ein neues, für alle gleich.
- **Taktiktraining**: endlos, die Schwierigkeit passt sich deiner Rätselwertung an (Elo, nur der erste Versuch zählt).
- **Mattaufgaben**: Matt in 1, 2 und 3. Beim letzten Zug zählt jedes Matt.
- **Zeit-Challenge**: 3 Minuten, 3 Leben, Rätsel werden immer schwerer, Rekord wird gespeichert.
- **Aus deinen Fehlern**: Fehler und Patzer aus deinen analysierten Partien gegen den Computer werden zu Rätseln.
- **Tipp** (erst die Figur, dann der Zug) und **Lösung zeigen**. Mit Hilfe gelöst zählt für die Wertung als nicht gelöst.
- **Rätsel selbst erzeugt** mit der eigenen Engine (`tool/make_puzzles.dart`): Selbstpartien mit absichtlichen Fehlern, dann nur Stellungen mit genau einem klar besten Zug. Keine fremde Datenbank, keine Lizenzfragen. Datei: `assets/puzzles/puzzles.json` (507 Rätsel, davon u. a. 42 Gabeln, 28 Spieße, 25 Abzugsangriffe, 13 Fesselungen, 94 Grundreihenmatts).
- Speicher: `chessverse.puzzles.v1`. Code: `lib/features/puzzles/`. Tests: `test/puzzle_test.dart`.

### Weitere Rätsel erzeugen
```
dart run tool/make_puzzles.dart 1800 1 a.json
dart run tool/make_puzzles.dart merge assets/puzzles/puzzles.json assets/puzzles/puzzles.json a.json
```
(1800 = Sekunden Laufzeit, 1 = Startwert für den Zufall.)

## Phase 6.9/6.10 (Alpha 0.11.0) – Fehlerbehebung, erste spielbare Alpha
- **Englisch komplett**: Alle Seiten, Meldungen, Engine-Stufen, Analyse-Erklärungen und Fehlermeldungen beim Import. Zugnotation auf Englisch (N/B/R/Q, O-O), intern bleibt sie deutsch.
- Übersetzen im Code: `tx('Deutsch', 'English')` und `san(notation)` aus `lib/core/l10n/strings.dart`.
- **Fehler behoben**: Die Zug-Animation brach ab, wenn die Schachuhr lief, und der erste Zug nach „Fortsetzen“ wurde nicht animiert.
- **Engine-Worker** wird mit Versionsnummer geladen (`engine_worker.js?v=…`), damit Browser nach einem Update nicht die alte Datei benutzen.
- **Robustheit geprüft** (`test/robustness_test.dart`): 140 Zufallspartien (normal + Chess960) mit Speichern, Fortsetzen und PGN hin und zurück, alle 960 Startstellungen, Analyse einer 960-Partie mit Rochade.
- Englisch-Tests: `test/english_test.dart`. Insgesamt 116 Tests.
- Web-Release-Build geprüft: `flutter build web --release` läuft durch (App-Code ca. 3 MB).
- Änderungsübersicht aller Versionen: `CHANGELOG.md`.

## Phase 6.8 (Alpha 0.10.0) – Einstellungen und Personalisierung
- **Personalisierung** (Profil → Personalisierung): Dunkel / Hell („Royal Ivory“) / wie Gerät, 6 Bretter (Royal Gold, Ebenholz, Smaragd, Saphir, Bordeaux, Marmor), 3 Figurensätze, Animationen an/aus + Geschwindigkeit. Mit Live-Vorschau.
- **Einstellungen** (Profil → Einstellungen): Zug-Hinweise, Koordinaten, letzten Zug markieren, Auto-Dame, Sound an/aus + Lautstärke + Probehören, Sprache Deutsch/English, Schriftgröße (Normal/Groß/Sehr groß), hoher Kontrast, Lizenzen, Zurücksetzen.
- Alles wird sofort gespeichert (`chessverse.settings.v1`, gleicher Speicher wie das Profil). Unbekannte/alte Werte fallen auf den Standard zurück.
- **Farben**: `AppColors` liest jetzt aus dem aktuellen Farbsatz (`AppPalette`: dunkel, hell, je mit hohem Kontrast). Neue Farben bitte immer über `AppColors` holen, nicht fest eintragen.
- **Sprache**: `lib/core/l10n/strings.dart` (`tr.navPlay` usw.). Seit 0.11.0 vollständig übersetzt.
- **Weitere Sprachen** (Chinesisch, Hindi, Spanisch, Arabisch, Französisch, Bengalisch, Portugiesisch, Indonesisch, Urdu, Russisch):
  Im Code bleibt alles bei `tx('Deutsch', 'English')`. Die Übersetzungen stehen in `tool/l10n/texts.txt`
  (eine Zeile je Text: Englisch|zh|hi|es|ar|fr|bn|pt|id|ur|ru). Nach neuen oder geänderten Texten:
  1. Fehlende Texte anzeigen: `cd tool/l10n/check`, `dart pub get`, `dart run bin/missing.dart`
  2. Zeilen in `tool/l10n/texts.txt` ergänzen
  3. Im Projektordner `dart run tool/l10n/build.dart` (schreibt `assets/l10n/*.json`)
  Fehlt eine Übersetzung, erscheint der Text auf Englisch. Neue chinesische Zeichen: `tool/l10n/zh_font.py`.
- **Figuren**: Celtic (Maurizio Monge, MIT), Fantasy (Maurizio Monge, MIT), Chessnut (Alexis Luengas, Apache 2.0). Lizenzen in `assets/pieces/…/LICENSE.txt`, SVG-Quellen in `design/pieces/`.
- **Sounds**: selbst erzeugt mit `tool/make_sounds.py` (numpy), Lizenz CC0 (`assets/sounds/LICENSE.txt`). Abspielen mit dem Paket audioplayers (MIT).
- Neue Tests: `test/settings_test.dart`.

## Phase 6.7 (Alpha 0.9.0) – Partieanalyse und Statistik
- **Analyse mit der eigenen Engine** (`lib/features/analysis/`), läuft im Hintergrund (Web Worker / Isolate). Jede beendete Partie wird automatisch analysiert (ca. 0,25 s je Stellung).
- Je Zug: Einstufung **Bester Zug / Gut / Ungenau / Fehler / Patzer** (nach Verlust an Gewinnchance: unter 1 / 5 / 10 / 15 / ab 15 Prozentpunkten), bester Alternativzug (grün auf dem Brett), Bewertung vorher/nachher.
- **Erklärungen in einfacher Sprache**, regelbasiert (keine KI, kein Internet): Matt übersehen, Matt zugelassen, Figur eingestellt, Schlagchance verpasst, Stellung verschlechtert.
- **Genauigkeit in %** je Spieler (Formel wie bei Lichess), **Bewertungsgraph** zum Antippen, Sprung zum ersten Fehler.
- Erreichbar über: Partie-Ende-Dialog („Analyse“), Partieverlauf → Partie → „Analyse“, Profil → „Partie analysieren“.
- **PGN/FEN einfügen:** fremde Partien (englische oder deutsche Notation, mit Kommentaren/Varianten) oder einzelne Stellungen analysieren. Werden nicht gespeichert und zählen nicht für die Spielstärke. Verständliche Fehlermeldung bei falschen Zügen.
- **Statistik:** Spielstärke-Verlauf als Diagramm, durchschnittliche Genauigkeit, Anzahl Ungenauigkeiten/Fehler/Patzer, häufigste Fehlerarten mit Tipp.
- Gespeichert werden nur die Engine-Rohdaten (Bewertung + bester Zug je Stellung, höchstens 200 Partien); Einstufung und Erklärungen werden daraus berechnet.
- Grenzen: Die Engine rechnet je Stellung nur kurz. Tiefe Opfer (z. B. berühmte Kombinationen) können fälschlich als Fehler gelten.

Geprüft am 11.12.2026 auf dem Linux-Testrechner: `flutter analyze` ohne Meldungen, `flutter test` 95/95 bestanden, Analyse im Browser über den Web Worker. Auf dem Windows-PC noch nicht getestet.

## Phase 6.6 (Alpha 0.8.0) – Speichern und Profil
- **Ohne Konto, nur auf diesem Gerät.** Speicher: Paket `shared_preferences` (flutter.dev, BSD-3-Clause; im Browser „localStorage“, auf Android die App-Einstellungen). Gekapselt hinter `KeyValueStore` (`lib/features/storage/key_value_store.dart`), damit später SQLite/Supabase eingesetzt werden kann, ohne die App umzubauen.
  - Warum nicht gleich SQLite: Im Browser bräuchte SQLite zusätzliche WebAssembly- und Worker-Dateien plus Code-Generator. Für Profil und einige hundert Partien reicht der einfache Speicher; der Wechsel ist vorbereitet.
- **Laufende Partie wird nach jedem Zug gespeichert** (Züge, Einstellungen, Restzeiten der Uhr). Startseite zeigt „Partie fortsetzen“. Im lokalen Spiel startet die Uhr nach dem Fortsetzen pausiert.
- **Partieverlauf** (Profil → Partieverlauf): alle beendeten Partien, Nachspielen Zug für Zug, „PGN kopieren“ (Standardformat, englische Notation, z. B. für Lichess). Höchstens 500 Partien.
- **Profil:** Name und Avatar-Farbe änderbar, Spielstärke (Elo-ähnlich, nur aus Partien gegen den Computer; Stufen-Werte 400–2100 sind Schätzungen), Level aus Erfahrungspunkten (Sieg 30, Remis 15, Niederlage 10), Serie (Tage in Folge mit einer beendeten Partie), Statistik je Modus und je Computer-Stufe.
- **Startseite** zeigt echte Werte statt Platzhaltern und begrüßt mit Namen; Avatar oben rechts öffnet das Profil.
- **Sync-fähig:** jede Partie und das Profil haben eine eindeutige ID (UUID) und `updatedAt`; Daten als JSON (`lib/features/storage/models.dart`).

Geprüft am 11.12.2026 auf dem Linux-Testrechner: `flutter analyze` ohne Meldungen, `flutter test` 81/81 bestanden, Web-Build und Screenshots in Chrome. Auf dem Windows-PC noch nicht getestet.

## Alpha 0.7.0 – Fundament-Update
- **material_ui statt material.dart:** Flutter 3.50 hat `package:flutter/material.dart` als veraltet markiert. Alle Dateien nutzen jetzt das offizielle Nachfolgepaket `material_ui` (Herausgeber flutter.dev, Lizenz BSD-3-Clause, kostenlos auch kommerziell). Aussehen unverändert.
- **App-ID:** `de.chessverse.app` (Android `namespace`/`applicationId`, Kotlin-Ordner `kotlin/de/chessverse/app/`), App-Name „ChessRegent“ in Android und im Browser (seit 0.92, vorher ChessVerse). App-ID, Paketname `chessverse` und Speicher-Schlüssel `chessverse.*.v1` bleiben bewusst gleich, damit gespeicherte Daten erhalten bleiben. App-ID vor der ersten Store-Veröffentlichung final festlegen, danach lässt sich die ID nicht mehr ändern.
- **Engine im Hintergrund:** Der Computer rechnet nicht mehr im Bedien-Thread.
  - Browser: Web Worker `web/engine_worker.js` (erzeugt aus `tool/engine_worker.dart`)
  - Android/iOS/Desktop: eigenes Dart-Isolate
  - Tests: rechnet direkt (wie bisher)
  - Abbrechen (Zurück, Neue Partie, Seite verlassen) beendet die Suche sofort
  - Falls der Worker fehlt, rechnet die App automatisch wie früher direkt weiter
- **Neue Figuren:** Satz „Celtic“ von Maurizio Monge (MIT-Lizenz), eingefärbt in Elfenbein/Creme und Schwarz mit Goldkontur, als PNG in 3 Auflösungen (`assets/pieces/`, Lizenz in `assets/pieces/LICENSE.txt`, bearbeitete SVGs in `design/pieces/`). Die alte Figuren-Schrift (Noto) wird nicht mehr verwendet.
- **Brett-Feinschliff:** dunkle Fuge im Goldrahmen, dezenter Lichtschimmer, goldene Zielpunkte/-ringe, weicher Schatten beim Ziehen
- **Aufräumen/Git:** neue `.gitignore` (keine Build-Ordner, keine Installer, keine Schlüssel/Passwörter)

Geprüft am 11.12.2026 auf dem Linux-Testrechner (Flutter 3.50.3): `flutter analyze` ohne Meldungen, `flutter test` 62/62 bestanden, `flutter build web` erfolgreich, Web Worker in Chrome gemessen (Stufe 9: Bedien-Thread hatte höchstens 13 ms Pause, vorher blockierte er pro Wurzelzug). Android nicht gebaut (kein Android SDK).

### Engine-Worker neu erzeugen (nur nach Änderungen an der Engine)
```
dart compile js -O2 -o web/engine_worker.js tool/engine_worker.dart
del web\engine_worker.js.deps web\engine_worker.js.map
```

## Alpha 0.6.1 – Übersichtlicher Spielstart
- „Neue Partie“ in klaren Schritten: 1. Gegner (Computer / Freund am selben Gerät / Online – deaktiviert, „Bald verfügbar“), 2. Stärke (Stufen-Leiste 1–9) und Farbe, 3. Zeit (4 große Kacheln, Rest unter „Mehr Zeitkontrollen“), Chess960 als Schalter, Rechenzeit des Computers unter „Weitere Einstellungen“
- Feste Leiste unten mit Zusammenfassung und großem Start-Button; alle bisherigen Optionen bleiben erhalten

## Phase 6.5 – Schachuhren und Chess960
- Einstellungsseite vor jeder Partie (`lib/features/play/game_setup_page.dart`): Variante, Zeitkontrolle, gegen den Computer zusätzlich Stufe/Farbe/Bedenkzeit
- Zeitkontrollen: Ohne Uhr, 1+0, 2+1 (Bullet), 3+0, 3+2, 5+0, 5+3 (Blitz), 10+0, 10+5, 15+10 (Rapid), 30+0, 30+20 (Klassisch), Eigene (Minuten + Inkrement); Einteilung nach Grundzeit + 40 × Inkrement
- Schachuhr (`chess_clock.dart`): läuft ab dem ersten Zug von Weiß, Inkrement nach jedem Zug, Warnfarbe bei wenig Zeit, Zehntelsekunden unter 10 s, Pause im lokalen Spiel
- Zeitüberschreitung beendet die Partie; Remis, wenn der Gegner nur König oder König + eine Leichtfigur hat
- Der Computer richtet seine Bedenkzeit nach der Uhr (ca. 1/30 der Restzeit + Inkrement)
- Chess960: alle 960 Startstellungen (Scharnagl-Nummer, Nr. 518 = normal), 960-Rochade (König auf den Turm ziehen), in Regeln und Engine; geprüft mit Chess960-Perft-Referenzwerten und Vergleich beider Umsetzungen
- Erreichbar über „Jetzt spielen“, Spielen → Lokales Spiel, Computergegner, Schachvarianten

## Alpha 0.5.0 – Stärkere Engine, 9 Stufen
- Neues schnelles Engine-Brett (`lib/features/engine/search_board.dart`): Zahlen statt Objekte, Züge ausführen/zurücknehmen, Zobrist-Schlüssel in zwei 32-Bit-Hälften (exakt auch im Browser); Perft-geprüft (Startstellung Tiefe 5 = 4.865.609 u. a.)
- Suche: PVS, Transpositionstabelle, Nullzug, Late-Move-Reductions, Schach-Verlängerung, Killer/History, Ruhesuche mit Delta-Pruning
- Bewertung: zusätzlich Läuferpaar, Doppel-/isolierte/Freibauern, Türme auf offenen Linien, Mobilität, Bauernschild vor dem König
- Neue Stufen 7 „Starker Vereinsspieler“, 8 „Experte“, 9 „Maximum“; Bedenkzeit wählbar (Kurz/Normal/Lang)
- Geschwindigkeit als JavaScript (Node, Linux-Testrechner): ca. 400.000–500.000 Stellungen/s, Stufe 9 erreicht in 3 s etwa Tiefe 9

## Phase 6.4 – Computergegner
- Eigene Engine (`lib/features/engine/chess_engine.dart`), bewusst KEIN Stockfish (GPL): Negamax mit Alpha-Beta, Iterative Deepening mit Zeitlimit, Ruhesuche, Zugsortierung (MVV-LVA), Bewertung aus Material + Positionstabellen, Wiederholung = Remis
- 6 Stufen: Neuling, Anfänger, Gelegenheitsspieler, Hobbyspieler, Fortgeschritten, Vereinsspieler (leichte Stufen mit Zufallszügen und Bewertungsrauschen)
- Rechnet in kleinen Stücken und gibt nach jedem Wurzelzug die Kontrolle an die Oberfläche zurück, damit die App auch im Browser bedienbar bleibt
- Spielen → Computergegner: Stufe und Farbe (Weiß/Zufall/Schwarz) wählen; der Computer ist mit Symbol, „Computer“ und Stufe gekennzeichnet
- Gemessen (11.12.2026, Linux-Testrechner): Stufe 6 erreicht Tiefe 5 nativ bzw. 4–5 als JavaScript in 3 s; Spielstärke geschätzt starkes Hobby- bis unteres Vereinsniveau, nicht gegen Menschen gemessen

## Phase 6.3 – Vollständige Schachregeln
- Rochade (kurz/lang, mit allen Bedingungen), En passant, Bauernumwandlung mit Auswahl (Dame, Turm, Läufer, Springer)
- Partie-Ende mit Dialog: Schachmatt, Patt, 50-Züge-Regel, dreifache Stellungswiederholung, ungenügendes Material (Remis wird automatisch erkannt)
- Zugliste in deutscher Notation (z. B. „1. e4 e5 2. Sf3“), FEN-Ein-/Ausgabe
- Zuggenerator mit Perft-Referenzwerten geprüft (Startstellung bis Tiefe 4 = 197.281, „Kiwipete“ bis Tiefe 3 = 97.862 u. a.)

## Phase 6.2 – Interaktives Schachbrett
- „Jetzt spielen“ (Home) und Spielen → Lokales Spiel öffnen ein Brett für zwei Personen an einem Gerät
- Figuren antippen oder per Maus/Finger ziehen; mögliche Zielfelder als Punkte, Auswahl und letzter Zug in Gold markiert
- Zugrecht, Schlagen, „Schach!“-Anzeige, keine Züge, die den eigenen König im Schach lassen, Bauer wird automatisch zur Dame
- Buttons: Zurück, Brett drehen, Neue Partie
- Eigene, kleine Schachlogik (`lib/features/board/chess_position.dart`), weiterhin keine Zusatzpakete
- Figuren: Zeichen aus Noto Sans Symbols 2 (SIL OFL), auf die 12 Schachfiguren verkleinert (6 KB), gebundelt in `assets/fonts/`

## Phase 6.1 – Grundgerüst
- Royal-Luxury-Theme (`lib/core/theme/`)
- Untere Navigation mit 5 Bereichen: Home, Spielen, Lernen, Karriere, Profil
- Startseite mit Begrüßung, Kennzahlen (Platzhalter), „Jetzt spielen“, Schnellzugriffen
- Alle Untermenüs als Platzhalterseiten
- Widget-Test für die Navigation (`test/widget_test.dart`)
- Noch keine Schachlogik, keine Zusatzpakete

Phase 6.1 geprüft am 11.12.2026 auf einem Linux-Testrechner mit Flutter 3.50.3: `flutter analyze` ohne Fehler, `flutter test` 2/2 bestanden, `flutter build web` erfolgreich. Auf dem Windows-PC noch nicht gestartet.

Hinweis (bis 0.6.1): Flutter 3.50 meldete `package:flutter/material.dart` als veraltet. Seit 0.7.0 erledigt (Paket `material_ui`).

## Ordnerstruktur
```
lib/
  main.dart                 Startpunkt
  app.dart                  MaterialApp + Theme
  core/
    app_info.dart           Name, Version, Phase
    theme/                  Farben (dunkel/hell/Kontrast), Schriften, Theme
    l10n/                   Texte Deutsch/Englisch, weitere Sprachen aus assets/l10n/
    navigation/             Untere Navigationsleiste
    widgets/                Wiederverwendbare Bausteine
  features/
    home/ play/ learn/ career/ profile/
    board/                  Schachlogik, Brett, Partie-Seite
    engine/                 Computergegner (Engine, Hintergrund-Start)
    play/                   „Neue Partie“-Seite
    storage/                Speichern: Profil, Partien, PGN, Spielstärke
    profile/                Profil, Partieverlauf, Partie ansehen, Statistik
    analysis/               Partieanalyse, PGN/FEN-Import, Diagramme
    settings/               Einstellungen, Personalisierung, Bretter, Figurensätze
    sound/                  Sounds (Zug, Schlagen, Schach, Spielende)
test/
  widget_test.dart
  chess_position_test.dart
  chess_engine_test.dart
  chess_clock_test.dart
  engine_runner_test.dart
  storage_test.dart
  analysis_test.dart
  settings_test.dart
  robustness_test.dart
  english_test.dart
  puzzle_test.dart
  academy_test.dart
  points_test.dart
tool/engine_worker.dart     Quelle für web/engine_worker.js
web/engine_worker.js        Engine als Web Worker (erzeugt)
assets/fonts/               Playfair Display + Lizenz (OFL)
assets/pieces/              Figuren (PNG, 1x/2x/3x) + Lizenzen (MIT, Apache 2.0)
assets/sounds/              Sounds (WAV, CC0)
tool/make_sounds.py         erzeugt die Sounds
design/pieces/              Figuren als SVG (Quelle)
```

## Einrichtung (einmalig, im Projektordner)
```
flutter create --project-name chessverse --org de.chessverse --platforms=web,android .
flutter pub get
flutter run -d chrome
flutter test
```
`flutter create .` ergänzt nur fehlende Plattform-Ordner (web/, android/) und überschreibt `lib/` und `test/` nicht.

## Versionen
| Version | Phase | Inhalt |
|---|---|---|
| Alpha 0.1.0 | 6.1 | Grundgerüst, Design, Navigation, Platzhalter |
| Alpha 0.1.1 | 6.1 | Royal-Luxury-Design überarbeitet: max. Breite 720 px, Hero mit Schachbrett-Motiv und Krone, Goldverläufe, Serifenschrift Playfair Display (OFL), Hover-Animationen |
| Alpha 0.2.0 | 6.2 | Interaktives Schachbrett: Lokales Spiel, Tippen/Ziehen, Markierungen, Zurück/Drehen/Neu |
| Alpha 0.3.0 | 6.3 | Vollständige Regeln: Rochade, En passant, Umwandlung mit Auswahl, Matt/Patt/Remis, Partie-Ende-Dialog, Zugliste, Perft-Tests |
| Alpha 0.4.0 | 6.4 | Computergegner mit eigener Engine, 6 Stufen, Farbwahl |
| Alpha 0.5.0 | 6.4 | Engine deutlich schneller/stärker, 9 Stufen, Bedenkzeit wählbar |
| Alpha 0.6.0 | 6.5 | Schachuhren (Presets + eigene Zeit), Zeitüberschreitung, Pause, Chess960 |
| Alpha 0.6.1 | 6.5 | Spielstart-Seite übersichtlich in Schritten, Online als „bald verfügbar“ |
| Alpha 0.7.0 | 6.5 | Fundament: material_ui, App-ID de.chessverse.app, Engine im Hintergrund, neue Figuren (Celtic, MIT), Brett-Feinschliff, Git vorbereitet |
| Alpha 0.8.0 | 6.6 | Speichern ohne Konto: Partie fortsetzen, Partieverlauf mit PGN, Profil (Name, Avatar, Spielstärke, Level, Serie, Statistik) |
| Alpha 0.9.0 | 6.7 | Partieanalyse (Einstufung, bester Zug, Erklärungen, Genauigkeit, Graph), PGN/FEN-Import, Statistik mit Spielstärke-Verlauf und Fehlerarten |
| Alpha 0.10.0 | 6.8 | Einstellungen und Personalisierung: Hell/Dunkel, 6 Bretter, 3 Figurensätze, Animationen, Sounds, Zug-Hinweise, Koordinaten, Auto-Dame, Deutsch/Englisch, große Schrift, hoher Kontrast |
| Alpha 0.11.0 | 6.9/6.10 | Erste spielbare Alpha: Englisch komplett, Animationsfehler behoben, Robustheitstests (Zufallspartien, Chess960), Release-Build geprüft, CHANGELOG |
| Alpha 0.12.0 | Lernplattform 1 | Rätsel: Tagesrätsel, Taktiktraining (adaptiv), Matt in 1–3, Zeit-Challenge, Rätsel aus eigenen Fehlern, Rekorde, eigener Rätsel-Generator |
| Alpha 0.13.0 | Lernplattform 2 | Schachakademie (3 Lernpfade, 6 Kurse, 18 Lektionen, Einstufungstest, Prüfungen, App-Zertifikate, Wiederholung), neue ChessRegent-Wertung ab 0 mit Bonus für starke Züge |
| Alpha 0.14.0 | Lernplattform 3 | Persönlicher Trainer (3 Persönlichkeiten, Tagesplan, Wochenziele, Ziele), Chess DNA, Second Chance, What If |
| Alpha 0.15.0 | Lernplattform 4 | Schachbibliothek: 31 Eröffnungen, 52 Begriffe, 6 klassische Partien, eigenes Repertoire, Favoriten, Notizen |
| Alpha 0.16.0 | Karriere | Karrieremodus offline: Spieler erstellen, 40 Computerspieler mit Charakter, 10 Turniere pro Saison (Schweizer System, Rundenturnier, Arena), Weltrangliste, Rivalen, Sponsoren, Wochenentscheidungen, virtuelle CV-Titel |
| Alpha 0.17.0 | Wettkampf | Wettkampfzentrum offline (Schweizer System, Rundenturnier, Arena, Bestenliste), 20 Erfolge, Tagesziele, Online-Vorschau mit Clan-Entwurf, Online-Konzept |
| Alpha 0.18.0 | Design | Volle Seiten: Hintergrund-Ornamente, Kachel-Raster, Startseite mit Tagesrätsel-Brett, Tageszielen, letzten Partien und Begriff des Tages, Banner mit echten Zahlen |
| Alpha 0.19.0 | Testrunde | Rundgang durch alle Seiten auf Handy und PC, 10 Layoutfehler behoben, Bibliothek mit Eröffnung des Tages |
| Alpha 0.20.0 | Online | Supabase: Gast-Anmeldung, Online-Partien mit Uhr und Wertung, Freunde per Code, Clans, Weltrangliste |
| Alpha 0.21.0 | Online | Chat mit Freunden und im Clan (Filter, Melden), Schnellsuche nach Wertung |
| Alpha 0.22.0 | Inhalte | Taktik-Motive in Rätseln, 3 neue Akademie-Kurse, 2 Klassiker, App-Symbol |
| Alpha 0.23.0 | Online | Server prüft jeden Zug und erkennt Matt/Patt selbst (schummelsicher) |
| Alpha 0.24.0 | Online | Remis anbieten, Revanche, Online-Partien im Verlauf und in der Analyse |
| Alpha 0.25.0 | Online | Arena-Turniere mit echten Spielern, automatische Paarung, Punkte-Serien |
| Alpha 0.26.0 | Online | Freunden live zuschauen, Spielerprofile mit Partienliste und Analyse |
| Alpha 0.26.1 | Fehlerbehebung | Frisches Spielerprofil, verlassene Partien in Live-Liste ausgeblendet |
| Alpha 0.27.0 | Online | Fernschach mit 1–7 Tagen pro Zug, „Du bist am Zug“ in der Partieliste |
| Alpha 0.28.0 | Online | Clan-Duelle: Clan gegen Clan mit automatischer Paarung und Clan-Punkten |
| Alpha 0.29.0 | Online | Rote Hinweis-Zähler: am Zug, Einladungen, Anfragen, Clan-Duelle |
| Alpha 0.30.0 | Online | Clan-Verwaltung: Offiziere, entfernen, Anführer übergeben, Clan bearbeiten |
| Alpha 0.31.0 | Online | Beendete Online- und Fernpartien werden im Verlauf nachgeholt |
| Alpha 0.32.0 | Online | Wochen-Rangliste und fünf Online-Abzeichen |
| Alpha 0.33.0 | Online | Kurznachrichten (feste Sätze) in der Partie |
| Alpha 0.34.0 | Online | Online-Statistik: Wertungsverlauf, Bilanz nach Farbe/Bedenkzeit/Gegner |
| Alpha 0.35.0 | Online | Zug bestätigen (Nie/Fernschach/Immer) und Zug vormerken |
| Alpha 0.36.0 | Online | Rätsel-Rangliste (Wertung/Zeit-Challenge, alle/Freunde) |
| Alpha 0.37.0 | Online | Spielerprofil: Symbol, Farbe, Land, Über mich, Lieblingseröffnung |
| Alpha 0.38.0 | Online | Turniere unter Freunden (jeder gegen jeden, 3–8 Spieler) |
| Alpha 0.38.1 | Fehlerjagd | Rundgang 710 Seiten ohne Fehler, kleine Layout-Verbesserungen |
| Alpha 0.39.0 | Design-Feinschliff | Profil-Bilanz, Lernen, Karriere, Wettkampf, Trainer, Erfolge |
| Alpha 0.40.0 | Design: Partie-Bildschirme | Spielerbilder, Zugliste, Breitbild mit Seitenleiste |
| Alpha 0.41.0 | Design: Rätsel und Analyse | Breitbild zweispaltig |
| Alpha 0.42.0 | Design: helles Design | Lesbare Auswahl-Knöpfe |
| Alpha 0.43.0 | Design: Begrüßung und Online-Listen | Neue Spieler, Spielerbilder in Listen |
| Alpha 0.44.0 | Design: Kurse und Karriere | Kurs-Kopf, Karriere übersichtlicher |
| Alpha 0.45.0 | Design: Bibliothek | Klassiker mit Jahres-Medaille, Repertoire-Hinweis |
| Alpha 0.46.0 | Design: Erste Schritte | Einstiegshilfe auf der Startseite |
| Alpha 0.47.0 | Design: Spielende und Akademie | Spielende-Fenster, Akademie-Kopf |
| Alpha 0.48.0 | Design: Online-Partie-Ende | Ergebnis-Karte und -Fenster |
| Alpha 0.49.0 | Design: Ergebnisse | Sterne für Lektionen, Rekord-Fenster |
| Alpha 0.50.0 | Fehler: Online in Neue Partie | Karte öffnet die Lobby |
| Alpha 0.51.0 | Design: Rätsel, Statistik, Verlauf | Kopf-Karte, Balken, Filter |
| Alpha 0.52.0 | Design: Eingabefelder, Clan | Einheitliche Felder, Clan-Wappen |
| Alpha 0.53.0 | Feinschliff: Laptop-Bildschirm | Uhr nicht mehr abgeschnitten |
| Alpha 0.54.0 | Feinschliff: kleine Handys | 360 px geprüft |
| Alpha 0.55.0 | Sicherheitsfragen | Clan verlassen, Freund entfernen |
| Alpha 0.56.0 | Tagesziele klarer | Ziel-Serie + Fortschrittsbalken |
| Alpha 0.57.0 | Sicherheitsfragen 2 | Turnier absagen/beenden |
| Alpha 0.58.0 | Große Schrift | Lange Wörter passen |
| Alpha 0.59.0 | Große Schrift 2 | Statistik, Freundescode |
| Alpha 0.60.0 | Kleinigkeiten | „Player“ auf Englisch |
| Alpha 0.61.0 | Mobile Board Update | Größeres Brett auf dem Handy, Hoch- und Querformat |
| Alpha 0.62.0 | Local Multiplayer Update | Zu zweit: Namen, Auto-Drehung, Remis, Aufgeben, Revanche |
| Alpha 0.63.0 | Glicko Rating Update | Glicko-Wertung Bullet/Blitz/Rapid/Computer |
| Alpha 0.64.0 | Statistics Update | Elo-Verlauf, Spielzeit, Serien |
| Alpha 0.65.0 | Achievement Update | 20 Royal Achievements |
| Alpha 0.66.0 | Royal Rank Update | Zehn Ränge von Royal Bronze bis ChessRegent Legend |
| Alpha 0.67.0 | Royal Banner Update | Profil-Banner mit 10 Kollektionen, Rang-Rahmen und Editor |
| Alpha 0.68.0 | Branding & App Icon Update | Eigenes Logo „Kronen-Turm“, neue App-Symbole und Store-Grafiken |
| Alpha 0.69.0 | Quality & Performance Update | Kalibrierte Computer-Stufen, Datensicherung, kompakte Erfolge |
| Alpha 0.70.0 | Royal Progression Update | Abschluss: Progression-Karte auf Home, Dokumentation |
| Alpha 0.71.0 | Nächstes Update | Namen-Fehler behoben, klare Elo-Anzeige im Profil |
| Alpha 0.72.0 | Nächstes Update | Gewertete Partien ohne Hilfen, Remis-Regeln nach FIDE |
| Alpha 0.73.0 | Nächstes Update | Einstufungstest mit Brett-Aufgaben, nur einmal |
| Alpha 0.74.0 | Nächstes Update | Analyse zweistufig, Stellungs-Speicher, Fortschritt mit Restzeit |
| Alpha 0.75.0 | Nächstes Update | Analyse: 10 Einstufungen, einfache Sprache, Pfeile, Bericht, Fehlertraining |
| Alpha 0.76.0 | Nächstes Update | Tagesrätsel nach Elo, jedes Matt zählt |
| Alpha 0.77.0 | Nächstes Update | 9 Gegner mit Namen und Charakter, gleichmäßigere Schwäche |
| Alpha 0.78.0 | Nächstes Update | 7 Trainer mit Porträt, als Gegner und Begleiter, Trainerstimme |
| Alpha 0.79.0 | Nächstes Update | Abschluss: Gesamttest und Dokumentation |
| Alpha 0.80.0 | Shop | Shop mit Premium, Designpaketen, Unterstützung (Testmodus) |
| Alpha 0.80.1 | Shop | Shop in der unteren Hauptleiste |
| Alpha 0.81.0 | Shop | Online-Konto löschen |
