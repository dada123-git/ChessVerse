# Changelog – ChessVerse

Alle wichtigen Änderungen, neueste zuerst.

## Alpha 0.19.0 – 11.12.2026 (Testrunde)
- Automatischer Rundgang durch rund 300 Seiten und Unterseiten, jeweils in Handy- (390 px) und PC-Breite (1366 px), auf Deutsch (dunkel) und Englisch (hell).
- Behoben: abgeschnittene Inhalte auf schmalen Bildschirmen – Goldknöpfe mit langer Beschriftung (Klassiker, Turniere, Clan), Steuerleiste der Partieanalyse, Zug-Karte der Analyse (Englisch), „Am Zug“-Zeile bei Turnier- und Trainerpartien, Bewertungszeile in What If/Second Chance, Wertungsverlauf in der Statistik, Zahlenleiste auf der Startseite.
- Bibliothek: neues Banner „Eröffnung des Tages“ mit Mini-Brett und Begriff des Tages.

## Alpha 0.18.0 – 11.12.2026 (Design-Update)
- Hintergrund: Schachbrett-Ornamente und auf breiten Bildschirmen große, blasse Goldfiguren an den Seiten.
- Kacheln mit Wasserzeichen-Symbol, Menüs im Raster (2–3 Spalten am PC).
- Startseite: Tagesrätsel mit Mini-Brett, Tagesziele, letzte Partien, Begriff des Tages. Am PC zweispaltig.
- Spielen und Lernen: Kopf-Banner mit deinen echten Zahlen (Wertung, Siege, Lektionen, Rätsel, Fortschrittsring) und Schnellknöpfen.
- Profil: letzte Partien und Menü im Raster. Karriere-Start: Titelweg und Vorschau auf Gegner. Wettkampfzentrum aufgeräumt.

## Alpha 0.17.0 – 11.12.2026 (Wettkampfzentrum, Erfolge, Online-Vorbereitung)
- Wettkampfzentrum (offline): eigene Turniere gegen Computerspieler, Schweizer System, Rundenturnier oder Arena, Feld leichter/gleich/stärker, lokale Bestenliste.
- 20 Erfolge (Abzeichen) für Partien, Rätsel, Lernen und Wettkampf. Nichts davon kann man kaufen.
- Tagesziele (1 Partie, 3 Rätsel, 1 Lektion oder Tagesrätsel) mit Tage-Serie.
- Online-Vorschau „Bald online“: Online spielen, Clans, Freunde, Chat, globale Rangliste. Datenmodell vorbereitet, Clan schon jetzt lokal entwerfen. Kein Konto, kein Server.
- Konzept docs/online-plan.md (Supabase Free-Plan, Tabellen, Sicherheit, nächste Schritte).
- Menüpunkte ohne Inhalt verlinkt: Chess DNA und Erfolge im Profil, Freunde, Online spielen, Turniere, Partieanalyse.

## Alpha 0.16.0 – 11.12.2026 (Karrieremodus, offline)
- Eigenen Spieler erstellen (Name, Land, Spielstil) und als Amateur starten.
- 40 erfundene Computerspieler mit Namen, Land, Wertung und Charakter.
- 10 Turniere pro Saison vom Verein bis zum Weltfinale: Schweizer System, Rundenturnier, Arena. Deine Partien spielst du am Brett, die anderen werden ausgewürfelt.
- Karriere-Wertung, virtuelle Weltrangliste, Rivalen mit direktem Vergleich, Sponsoren, Preisgeld (virtuelle Taler).
- Wochenentscheidungen (Training, Erholung, Interview, Trainerstunde, Simultan), Energie und Form, Schlagzeilen und Saisonende.
- Virtuelle Titel CV-Vereinsspieler bis CV-Großmeister und CV-Weltmeister, klar als „kein FIDE-Titel“ gekennzeichnet.
- Turnierpartien: Gegnername am Brett, kein Zurücknehmen.

## Alpha 0.15.0 – 11.12.2026 (Lernplattform, Etappe 4: Schachbibliothek)
- Eröffnungslexikon: 31 Eröffnungen mit ECO-Code, Idee, Brett zum Nachspielen, Suche und Filter (auch „Für Einsteiger“).
- 52 Schachbegriffe einfach erklärt, mit Suche und Kategorien.
- 6 klassische Partien (1750–1912, gemeinfrei), z. B. Opernpartie und Unsterbliche Partie.
- Mein Repertoire: Eröffnungen als Weiß/Schwarz sammeln, eigene Zugfolgen eingeben, ab dem Ende gegen den Computer weiterspielen.
- Favoriten (Stern) und eigene Notizen, auch für eigene Partien im Verlauf.

## Alpha 0.14.0 – 11.12.2026 (Lernplattform, Etappe 3: Trainer)
- Persönlicher Trainer mit 3 Persönlichkeiten (Leo, Vera, Bruno), Tagesplan und Wochenzielen aus deinen echten Daten.
- Ziele wählbar (z. B. 500/1000 Punkte, Anfängerpfad, 100 Rätsel).
- Chess DNA: Spielstil, Stärken, Schwächen und häufigste Fehlerart aus deinen analysierten Partien.
- Second Chance: verlorene Partien ab dem größten Fehler neu spielen.
- What If: in der Analyse jede Stellung frei weiterspielen, mit Bewertung.

## Alpha 0.13.0 – 11.12.2026 (Lernplattform, Etappe 2: Schachakademie)
- Schachakademie: 3 Lernpfade, 6 Kurse, 18 Lektionen mit Erklärungen, Brett-Aufgaben und Quiz.
- Einstufungstest, Prüfungen, App-Zertifikate (kein offizieller Titel).
- Wiederholung schwacher Themen (Akademie + Rätsel).
- Neue ChessVerse-Wertung: Start bei 0, am Anfang mehr Plus und weniger Minus, Bonus für starke Züge nach der Analyse. Alte Partien werden automatisch nachgerechnet.

## Alpha 0.12.0 – 11.12.2026 (Lernplattform, Etappe 1: Rätsel)
- Neue Rätsel-Übersicht mit Wertung und Rekorden.
- Tagesrätsel, Taktiktraining (passt sich an), Matt in 1/2/3, Zeit-Challenge (3 Min., 3 Leben).
- Rätsel aus eigenen Fehlern (aus der Partieanalyse).
- Tipps und Lösung anzeigen.
- Rätsel mit der eigenen Engine erzeugt (tool/make_puzzles.dart), keine fremden Daten.

## Alpha 0.11.0 – 11.12.2026 (Phase 6.9/6.10, erste spielbare Alpha)
- Englische Oberfläche vollständig (inkl. Notation N/B/R/Q, Analyse-Texte, Fehlermeldungen).
- Behoben: Zug-Animation brach bei laufender Schachuhr ab; erster Zug nach „Fortsetzen“ ohne Animation.
- Engine-Worker mit Versionsnummer, damit nach Updates keine alte Engine aus dem Browser-Zwischenspeicher kommt.
- Neue Robustheitstests: Zufallspartien normal + Chess960, alle 960 Startstellungen, Analyse einer 960-Partie. 116 Tests.
- Web-Release-Build geprüft.

## Alpha 0.10.0 – Einstellungen und Personalisierung
- Hell/Dunkel/Gerät, hoher Kontrast, Schriftgröße, 6 Bretter, 3 Figurensätze, Animationen, Sounds, Zug-Hinweise, Koordinaten, Auto-Dame, Deutsch/Englisch (Grundgerüst).

## Alpha 0.9.0 – Partieanalyse
- Einstufung jedes Zugs (Bester/Gut/Ungenau/Fehler/Patzer), Erklärungen, Genauigkeit, Bewertungsgraph, PGN/FEN-Import, Statistik.

## Alpha 0.8.0 – Speichern und Profil
- Partie fortsetzen, Partieverlauf mit PGN, Profil mit Spielstärke, Level und Serie.

## Alpha 0.7.0 – Fundament
- material_ui, App-ID de.chessverse.app, Engine im Hintergrund (Web Worker), Celtic-Figuren.

## Alpha 0.6.x – Schachuhren und Chess960
- Uhren mit Presets und eigener Zeit, Zeitüberschreitung, Pause, Chess960, Spielstart in Schritten.

## Alpha 0.5.0 / 0.4.0 – Computergegner
- Eigene Engine, 9 Stufen, Bedenkzeit wählbar.

## Alpha 0.3.0 / 0.2.0 – Brett und Regeln
- Interaktives Brett, alle Regeln (Rochade, En passant, Umwandlung, Matt/Patt/Remis).

## Alpha 0.1.x – Grundgerüst
- Navigation, Royal-Luxury-Design.
