# ChessVerse – Alpha 0.7.0

All-in-One-Schach-App (Flutter/Dart), Design „Royal Luxury“.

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
    theme/                  Farben, Schriften, Theme
    navigation/             Untere Navigationsleiste
    widgets/                Wiederverwendbare Bausteine
  features/
    home/ play/ learn/ career/ profile/
    board/                  Schachlogik, Brett, Partie-Seite
    engine/                 Computergegner (Engine, Hintergrund-Start)
    play/                   „Neue Partie“-Seite
test/
  widget_test.dart
  chess_position_test.dart
  chess_engine_test.dart
  chess_clock_test.dart
  engine_runner_test.dart
tool/engine_worker.dart     Quelle für web/engine_worker.js
web/engine_worker.js        Engine als Web Worker (erzeugt)
assets/fonts/               Playfair Display + Lizenz (OFL)
assets/pieces/              Figuren (PNG, 1x/2x/3x) + Lizenz (MIT)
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
