# ChessRegent – „Nächstes Update“ (Alpha 0.71 bis 0.79)

Stand: 16.12.2026. Aufbauend auf 0.70, nichts neu gebaut, was schon lief.

## Behobene Fehler

| # | Fehler | Lösung | Version |
|---|--------|--------|---------|
| 1 | Eigener Name sprang auf „Player“ zurück | Name wird überall gleich angezeigt (displayName), beim Ändern auch im Online-Profil gespeichert und nach Neustart/Speicherverlust von dort wiederhergestellt. Leere Eingabe überschreibt nie. | 0.71 |
| 2 | „Unranked – Computer Elo 778?“ unklar | Kein „?“ mehr. Online-Elo und Computer-Elo getrennt, Status in Worten („Vorläufige Wertung – deine Spielstärke wird noch ermittelt“). | 0.71 |
| 3 | Partie endete automatisch bei dreifacher Wiederholung / 50 Zügen | Nur noch beanspruchbar („Remis fordern“); automatisch erst bei fünffacher Wiederholung / 75 Zügen (FIDE). | 0.72 |
| 4 | Zeit abgelaufen: zu oft Remis (z. B. Springer gegen Bauer) | Remis nur, wenn mit keiner Zugfolge mehr Matt möglich ist. | 0.72 |
| 5 | Zurücknehmen in gewerteten Partien möglich | Gewertet = kein Zurücknehmen, keine Hilfen. Frei = Zurücknehmen erlaubt, zählt nicht. | 0.72 |
| 6 | Einstufungstest beliebig oft, Ergebnis überschrieben | Nur einmal pro Konto, danach grüner Haken „Abgeschlossen“; Wiederholung ist nur Übung. | 0.73 |
| 7 | Computer spielte abwechselnd perfekt und absurd | Statt Zufallszügen „Ausrutscher“ unter vernünftigen Zügen. | 0.77 |

## Neue Funktionen

- **Aufgeben** gegen den Computer jederzeit, mit Sicherheitsfrage, zählt als Niederlage, steht im Verlauf (0.72).
- **Einstufungstest** mit 2 Fragen und 10 Brett-Aufgaben (Matt, Taktik, Vorausrechnen), Ergebnis als geschätzte Elo (0.73).
- **Analyse schneller**: schneller erster Durchgang, danach gründlich im Hintergrund; Stellungs-Speicher (keine doppelte Rechnung); Fortschritt mit %, Zug X von Y, Restzeit, Abbrechen; Knöpfe „Schnell“/„Gründlich“ (0.74).
- **Analyse neu**: 10 Einstufungen (Brillant … Grober Fehler, Verpasste Chance, Eröffnungszug), einfache Sprache mit Notation in Klammern, Motiv-Erklärungen, Pfeile und Farbfelder, Bewertungsbalken, Bericht mit Genauigkeit, Fehlerliste, Schlüsselmomenten, persönlicher Zusammenfassung, „Fehler üben“ (0.75).
- **Tagesrätsel nach Elo** in 4 Stufen; jedes Matt zählt als Lösung (0.76).
- **9 Computer-Gegner** mit Namen und Charakter (Lotte … Nova) (0.77).
- **7 Trainer** mit Porträt und Profil, als Gegner mit Kommentaren, als Begleiter (Profilkarte, Training, Analyse-Tipp), Herausforderungen, **Trainerstimme** mit an/aus, Lautstärke, Überspringen (0.78).

## Geprüft (in der Cloud, nicht auf dem PC)

- Automatische Tests: 328 Tests grün (Stand 0.78), darunter neue Tests für Name, gewertete Partie, Aufgeben, Remis-Regeln, Einstufungstest, Analyse-Speicher/Abbrechen, Einstufungen, Tagesrätsel, Trainer.
- Klick-Rundgang über alle 5 Bereiche, Deutsch und Englisch (rund 1.600 Bildschirmzustände): 0 Fehler, 0 Überläufe.
- Spielstärke-Reihenfolge der Stufen 1–4 per Selbstspiel geprüft (jede Stufe schlägt die darunter klar).
- Sichtprüfung per Screenshot: Trainer-Seite, Neue Partie mit Trainerauswahl.

## Grenzen / offen

- Elo-Werte der Stufen sind Schätzungen (Selbstspiel übertreibt Abstände).
- Trainerstimme nutzt die Stimmen des Browsers; welche Stimmen es gibt, hängt vom Gerät ab. Auf dem PC noch nicht gehört.
- „Brillant“ und „Hervorragend“ werden nach Regeln erkannt (Opfer bzw. sofortige Bestrafung eines Fehlers), nicht perfekt.
- Alles auf dem PC noch NICHT getestet.
