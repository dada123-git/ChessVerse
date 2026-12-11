# ChessVerse – Alpha 0.11.0

All-in-One-Schach-App (Flutter/Dart), Design „Royal Luxury“.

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
- **App-ID:** `de.chessverse.app` (Android `namespace`/`applicationId`, Kotlin-Ordner `kotlin/de/chessverse/app/`), App-Name „ChessVerse“ in Android und im Browser. Name ist noch vorläufig: vor der ersten Store-Veröffentlichung final prüfen, danach lässt sich die ID nicht mehr ändern.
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
    l10n/                   Texte Deutsch/Englisch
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
