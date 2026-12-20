# Royal Progression (Alpha 0.61–0.70)

Kurze Übersicht und die wichtigsten Entscheidungen. Stand: Alpha 0.70.0.

## Wertung (Glicko-1)
- Vier getrennte Wertungen: Bullet, Blitz, Rapid, Computer. Start 1200, RD 350.
- Minimum-RD 45, Inaktivität: RD wächst um c = 11 pro Tag (bis 350).
- Vorläufig bei weniger als 10 Partien oder RD über 150 (Anzeige mit „?“).
- Online-Kategorie nach geschätzter Dauer = Grundzeit + 40 × Inkrement:
  unter 3 Min. Bullet, unter 10 Min. Blitz, sonst Rapid (Fernschach = Rapid).
- Online-Elo rechnet der Server (supabase/016_glicko.sql), die App übernimmt sie.
- Keine Elo: lokale 2-Spieler-Partien, Computerpartien mit Zugrücknahme.
- Jede Partie wird höchstens einmal gewertet (Partie-ID).
- Computer-Stufen (kalibriert per Selbstspiel, 0.69):
  300, 650, 950, 1200, 1450, 1550, 1750, 1850, 1950. Feste RD 60.

## Ränge
I Royal Copper (unter 1000), II Royal Bronze … X ChessRegent Legend (ab 2600), je 200 Punkte.
Öffentlicher Rang = höchster bestätigter Online-Rang. Computer-Rang separat.
Belohnungen richten sich nach dem höchsten je bestätigten Rang (alle
Kategorien, auch Computer – damit sie offline erreichbar sind) und bleiben
nach einem Abstieg.

## Erfolge
20 Royal Achievements (Partien, Siege, Online-Serie, Spielzeit, Treue,
bestätigte Online-Elo). „Partien“ und „Siege“ = Computer + online; lokale
Partien zählen für Spielzeit und Treue. Treue = mindestens eine gültige
Partie (≥ 2 Züge) pro Tag. Einmal erreicht, für immer gespeichert.

## Banner
10 Kollektionen mit eigenem Muster, Rang-Rahmen, Editionen nach Erfolgen
(0/5/10/15/20 = Standard/Rare/Epic/Legendary/Mythic), Schachmotive, Wappen,
bis zu 3 Erfolge. Viele Teile kommen über Spielen, Siege und Serien, nicht
über Elo. Keine Animationen, keine Profilbilder, nichts käuflich.

## Logo
„Kronen-Turm“: eigener Art-Déco-Turm mit Krone und Raute im Achteck.
Quelle für alle Größen: `python tool/make_icons.py` (Dateien in design/brand/).

## Daten
Alles lokal unter festen Schlüsseln (`chessverse.<bereich>.v1`, JSON).
Neu: ratings, lifetime, achievements, banner. Datensicherung in den
Einstellungen (Text, ohne Online-Anmeldung). Dasselbe Format ist für eine
spätere Cloud-Speicherung gedacht: je Schlüssel ein Eintrag pro Konto.
