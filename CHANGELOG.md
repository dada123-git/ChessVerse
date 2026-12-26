# Changelog – ChessRegent

© 2026 David Erdtmann. Alle Rechte vorbehalten. Entwickelt von David Erdtmann.

Alle wichtigen Änderungen, neueste zuerst.

## Beta 1.4.4 – 26.12.2026

Elo je Bedenkzeit
- Statt einer „Online-Wertung“, die zwischen Blitz und Rapid sprang, gibt es überall getrennte, beschriftete Zahlen: Blitz-Elo und Rapid-Elo.
- Ohne gespielte Partie steht dort „Noch keine Wertung“ statt 1200.
- Bullet erscheint nur, wenn du es schon gespielt hast (geht nur in Arenen und Clan-Duellen).
- In einer Partie, in der Lobby und in Arenen steht die Elo der jeweiligen Bedenkzeit. Am Ende siehst du, welche Elo sich geändert hat.
- Der Wertungsverlauf in der Online-Statistik ist nach Bedenkzeit getrennt.
- Die Computer-Zeile unter „Ränge“ und der gemischte Elo-Durchschnitt bei Clans sind weg.

## Beta 1.4.3 – 26.12.2026

Sprache leichter finden (Wunsch eines Testers)
- Neuer Sprachknopf mit Weltkugel auf dem Begrüßungsbildschirm und oben auf der Startseite. Jede Sprache steht dort in ihrer eigenen Schreibweise.
- In den Einstellungen steht die Sprache jetzt ganz oben.
- Beim allerersten Start übernimmt die App die Sprache des Geräts; gibt es sie nicht, erscheint Englisch. Eine schon gewählte Sprache bleibt.

Russisch
- Neue Sprache: Russisch (alle Texte). Züge stehen in internationaler Schreibweise (Nf3), Datum und Kommazahlen in russischer.

## Beta 1.4.2 – 26.12.2026

Feedback eines Testers
- Einstufung und Lektionen: Das Brett bleibt während einer Aufgabe auf deiner Seite und dreht sich nicht mehr nach jedem Zug.
- Freunde herausfordern: Bedenkzeit und Farbe sind jetzt wählbar, auch Fernschach mit 24 Stunden, 3 oder 7 Tagen pro Zug (vorher immer 5+3).
- Offene Fernschach-Einladungen bleiben 3 Tage bestehen, auch wenn du nebenbei eine schnelle Partie suchst (SQL 026).
- Chat in der Partie: Gegen Freunde kannst du während des Spiels eigene Nachrichten schreiben. Neue Nachrichten erscheinen kurz als Sprechblase.
- Vor der ersten eigenen Nachricht fragt die App nach dem Alter (mindestens 13) und den Chat-Regeln. Ein- und ausschalten unter Einstellungen, Online-Partien.

## Beta 1.4.1 – 25.12.2026

Rückmeldungen direkt in der App (nur Besitzer-Konto)
- Neuer Posteingang „Rückmeldungen“: Tipps, Fehler und Lob der Spieler mit Name, Uhrzeit, Sternen, Version und Gerät. Abhaken und Löschen möglich.
- Zu finden auf der Startseite (statt „Rückmeldung geben“) und unter Profil → Konto. Eine rote Zahl zeigt, wie viele noch offen sind.
- Alle anderen Spieler sehen weiterhin nur „Rückmeldung geben“.
- Neue SQL-Datei: 025_feedback_inbox.sql (vor dem Online-Stellen ausführen).

## Beta 1.4.0 – 25.12.2026

Enthält auch alle Korrekturen aus Beta 1.3.1.

Coach
- Coach erkennt jetzt die Fehlerart: „Figur eingestellt“, „Drohung übersehen“, „Deckung aufgegeben“, „Gabel zugelassen“, „Matt zugelassen“, „Matt verpasst“, „Gewinn verpasst“, „Stellung verschlechtert“ – mit Erklärung, wie man den Fehler beim nächsten Mal merkt. Die betroffene Figur wird auf dem Brett rot markiert. Der bessere Zug bleibt weiterhin versteckt.
- Neue Datenleiste im Coach-Bereich (Trainingspartie): Material, Entwicklung, König, bedrohte eigene Figuren, Ziele beim Gegner, Anzahl Züge – mit „?“-Erklärung.
- Coach-Bericht nach jeder Trainingspartie: Genauigkeit in %, Vergleich mit deinem Schnitt, Kurve der Gewinnchance, Genauigkeit je Abschnitt (Eröffnung/Mittelspiel/Endspiel), Fehlerarten, die drei Schlüsselmomente (besserer Zug erst auf Knopfdruck), Wendepunkt, beste Serie und ein Ziel für die nächste Partie.
- Coach-Seite: neuer Bereich „Dein Lernverlauf“ (Genauigkeit der letzten Partien als Balken, Trend, häufigste Fehlerarten).

Ranglisten
- Neue Ranglisten-Seite: Elo getrennt nach Bullet, Blitz und Rapid, Punkte der Woche und des Monats, Rätsel-Wertung, Zeit-Challenge und Clans.
- Vergleich weltweit, im eigenen Land, unter Freunden oder im Clan.
- Siegertreppchen für die ersten drei, dazu die Besten der letzten Woche.
- Der eigene Platz steht immer oben, auch außerhalb der besten 50, mit den Nachbarn in der Liste und der Veränderung seit dem letzten Besuch.
- Bots stehen nicht mehr in den Ranglisten. Schalter für den Besitzer: Profil → Konto → „Online-Gegner (Bots)“.
- Neue SQL-Datei: 024_leaderboards.sql (vor dem Online-Stellen ausführen).

Zehn Sprachen
- Neun neue Sprachen: Chinesisch, Hindi, Spanisch, Arabisch, Französisch, Bengalisch, Portugiesisch, Indonesisch und Urdu. Mit Englisch sind damit die zehn größten Sprachen der Welt dabei, dazu Deutsch.
- Auswahl unter Einstellungen > Sprache. Es wird nur die gewählte Sprache geladen.
- Arabisch und Urdu laufen von rechts nach links; Brett, Züge und Uhren bleiben wie gewohnt.
- Züge, Datum und Kommazahlen erscheinen in der Schreibweise der Sprache.
- Fehlermeldungen beim Anmelden und online erscheinen jetzt auch auf Englisch übersetzt (vorher teils deutsch).

## Beta 1.3.1 – 24.12.2026

Große Fehlersuche durch die ganze App.

Konto und Spielstand
- App ohne Internet geöffnet: Man wird nicht mehr abgemeldet, und das Gast-Konto (Wertung, Freunde) geht nicht mehr verloren.
- Ein Konto auf zwei Geräten: Der neuere Spielstand wird nicht mehr überschrieben. Ohne eigene Änderung wird er beim Start geladen, sonst fragt die App.
- Ist der Spielstand im Konto gerade nicht erreichbar, bietet die App „Nochmal versuchen“ an, statt ihn zu überschreiben.
- Ohne Internet steht jetzt ein verständlicher Hinweis statt einer technischen Meldung.
- Ohne Internet gestartet: Verbindung und Speichern werden später nachgeholt.
- Auch gelöste Rätsel und Lektionen zählen als eigener Spielstand.

Online
- Fünffache Stellungswiederholung und 75-Züge-Regel beenden die Partie (blieb vorher hängen).
- Uhr stimmt nach dem Wiederöffnen einer Partie und nach einem Remis-Angebot.
- Vorgemerkter Zug geht nicht mehr verloren, wenn der Gegner sehr schnell antwortet.
- Nimmt man eine andere Partie an, wird die eigene wartende Herausforderung zurückgezogen. Keine zwei Partien übereinander mehr.
- Zug nicht gesendet (kein Internet): Das Brett springt zurück, statt zu hängen.
- Bot zieht nach einer Verbindungsstörung weiter. Doppeltippen verschickt keine doppelten Einladungen.
- Nach dem Abmelden verschwinden die roten Zahlen.
- Weniger Neuzeichnen während der Partie (spart Akku).

Partie, Analyse, Rätsel
- Zurücknehmen oder „Neue Partie“ direkt nach dem Ende: Das alte Ergebnis erscheint nicht mehr über der laufenden Partie.
- Läuft die Zeit bei der Bauernumwandlung ab, kommt das Ergebnis nur einmal.
- „Neue Partie“ mit Coach fängt wirklich frisch an.
- Zurückgenommene und neu beendete Partien werden neu analysiert.
- Serien und Karteikarten stimmen auch bei der Zeitumstellung.
- Menüs und Online-Partie passen auch quer, auf kleinen Handys und bei großer Schrift.

## Beta 1.3.0 – 24.12.2026

Figuren-Bewegung zum Anpassen (Einstellungen > Spiel > Figuren-Bewegung, eigene Seite mit Vorschau-Brett).

- Vier Stile: Gleiten (Standard), Schleichen, Laufen, Hüpfen. Für alle Figuren oder nur für das Pferd.
- Schwung, Lauf-Tempo (50–200 %), Schatten, Pferd schaut in Laufrichtung, Pferd springt über Figuren.
- Lauf-Klänge: passend zur Figur, Holz, Hufe, Stein, Rüstung, Schnee, Zauber oder aus, mit eigener Lautstärke. Alle selbst erzeugt.
- Läuft eine Figur, kommt der Zug-Klang erst, wenn sie ankommt.

## Beta 1.2.0 – 24.12.2026

Neue Themen-Designs, alle selbst gezeichnet und ohne geschützte Marken oder Filmfiguren.

- Figuren: Raumflotte, Wunderland, Olymp, Wikinger, Gruselschloss, Piratenbucht.
- Bretter: Sternenflug, Spielkarten, Tempel, Fjord, Spuknacht, Karibik.
- Shop: Designpakete „Sagen & Legenden“ und „Abenteuer“ (je 1,99 €, Testmodus), beide in Premium enthalten.

## Beta 1.1.0 – 24.12.2026

- „Passwort vergessen?“ beim Anmelden: E-Mail eingeben, Link aus der Mail antippen, neues Passwort wählen, fertig angemeldet. Abgelaufene Links werden verständlich erklärt. Braucht in Supabase einen eigenen Mail-Versand (SMTP).
- Bedenkzeiten stehen überall unter ihrer Überschrift (Bullet, Blitz, Rapid, Klassisch) mit kurzer Erklärung: neue Partie, Online-Lobby, Arena, Turnier und Clan-Duell. Beim Einrichten einer Partie sind alle Zeiten sofort sichtbar.
- Coach verrät den besseren Zug nicht mehr sofort: erst „Besseren Zug zeigen“ antippen oder „Selbst nochmal versuchen“.
- Verpasstes Matt wird nur angedeutet („Willst du es selbst finden?“).
- Partie hält nur noch bei groben Fehlern an, „Überspringen“ statt „Weiterspielen“.
- Neuer Schalter „Wenig Hilfe / Viel Hilfe“ im Coach-Bereich; Tipps nur noch in wichtigen Momenten.
- Figuren laufen schöner (Personalisierung > Animationen > „Laufen“). Standard bleibt „Gleiten“.

## Beta 1.0.0 – 24.12.2026

Premium bekommt Inhalt. Alles bisher Kostenlose bleibt kostenlos, nichts davon bringt Elo oder Vorteile in Partien.

- 7 Tage Premium gratis testen: einmalig, endet von selbst, kein Abo, nichts wird abgebucht.
- Premium-Übersicht (Profil und Shop) mit allen Extras, dazu Erklärseiten für alle ohne Premium.
- Spiegelgegner: Der Computer spielt die eigenen Eröffnungen aus dem Partieverlauf und ungefähr mit der eigenen Genauigkeit (geschätzt). Auch als „früheres Ich“ aus Partien, die älter als 60 Tage sind. Ohne Elo.
- Statistik Plus: Punkte nach Eröffnung, Farbe, Monat, Tageszeit, Wochentag, Genauigkeit je Phase, verspielte und gerettete Partien, kurze Hinweise erst ab genug Partien. Bis zu 25 Partien am Stück analysieren.
- Partie-Sammlungen: Lieblingspartien, Ordner, Notizen, Suche, PGN-Export. Gemerkte Partien werden nie automatisch gelöscht.
- Schach-Rückblick als Bildkarte zum Teilen: Jahr für alle gratis, Monate mit Premium.
- Brett-Werkstatt: eigene Brettfarben mit Prüfung, ob die Felder gut zu unterscheiden sind.
- Klangpakete Kristall, Samt, Palast, Arcade (selbst erzeugt, CC0). Probehören geht immer.
- 6 neue Figurensätze (Porzellan, Skizze, Buntglas, Weltraum, Zuckerbäcker, Roboter) und 6 neue Bretter (Fliesen, Schiefertafel, Roter Samt, Galaxie, Zuckerguss, Platine), Pakete „Kunstkammer“ und „Weltraum & Naschwerk“ (je 1,99 €, Preisvorschlag, Testmodus).

Animationen:

- Figuren können laufen: Personalisierung > Animationen > Figuren-Bewegung „Laufen“. Der Springer geht sein L Feld für Feld. Standard bleibt „Gleiten“.
- Spielanfang: Ein Tor mit den Namen öffnet sich über dem Brett.
- Spielende: Der König der Verliererseite kippt um, danach Siegerehrung mit Podest und Krone. Abschaltbar, Antippen überspringt.

Coach:

- Der Coach erkennt 31 Eröffnungen aus der Schachbibliothek, auch bei vertauschter Zugreihenfolge, und erklärt einmal je Partie ihre Idee („Wir sind jetzt in der Eröffnung ‚Italienische Partie‘. Die Idee: …“), sowohl nach deinem Zug als auch nach seinem eigenen.
- Für Einsteiger (Coach-Stärke bis 500 Elo) erklärt er beim ersten Zug jeder Figurenart, wie sie zieht (Springer im L, Läufer schräg usw.).
- Die Schlussworte nennen jetzt die wichtigste Lehre der Partie, also die häufigste Schwäche, mit einem konkreten Tipp.

Behoben:

- Datensicherung und Konto-Spielstand enthalten jetzt auch Karteikarten und Königsbriefe (fehlten bisher).
- Lange Überschriften laufen auf kleinen Handys mit großer Schrift nicht mehr über den Rand.

## Beta 0.99.0 – 24.12.2026

Neue Premium-Designs: 10 Figurensätze und 10 Bretter.

- Figuren: Regent, Art déco, Siegel, Ritterhof, Kristall, Edelholz, Atelier, Neon, Pixel, Katzenhof. Alle eigens für ChessRegent gezeichnet (assets/pieces/LICENSE_CHESSREGENT.txt).
- Bretter mit Bild: Nussbaum, Carrara, Pergament, Jade, Roségold, Sternennacht, Nordlicht, Gletscher, Neonstadt, Lava. Ein fertiges Bild je Brett; bei hohem Kontrast bleiben klare Farben.
- Shop: Designpakete „Königshof“, „Natur & Edelstein“, „Spaß & Neon“ (je 1,99 €, Testmodus), alle in Premium enthalten. „Alle Designpakete“ heißt jetzt „Doppelpaket Gala + Juwelen“.
- Personalisierung: Das Vorschau-Brett bleibt beim Blättern oben stehen.
- Bisher kostenlose Figuren und Bretter bleiben kostenlos. Nur Optik, kein Spielvorteil.

## Beta 0.98.0 – 23.12.2026

Flüssiger auf Handys, ohne sichtbare Änderung am Design.

- Hintergrund und Schachbrett-Muster werden einmal gezeichnet und dann als fertiges Bild gezeigt (lib/core/widgets/baked_paint.dart), statt bei jedem Scroll-Schritt neu.
- Web: Es wird direkt auf den Bildschirm gezeichnet, ein Kopierschritt je Bild entfällt (web/flutter_bootstrap.js).
- Schwache Handys: Bleibt die App unter 25 Bildern pro Sekunde, senkt sie die Auflösung in höchstens zwei Schritten (lib/core/performance). Gilt 7 Tage auf dem Gerät, dann wird neu gemessen. Schnelle Geräte bleiben unverändert scharf.
- Lernen, Karriere, Profil, Shop und Spielen werden erst beim ersten Öffnen aufgebaut.
- Tipp-Effekt: ruhige Welle statt Glitzer (Glitzer stockte beim ersten Antippen).
- Emojis und Sonderzeichen kommen aus der App selbst (web/fonts, Noto, OFL) statt von Google. Der Google-Abschnitt in der Datenschutzerklärung entfällt. Chinesische, japanische und koreanische Schrift ist nicht enthalten.

Coach: Ermutigung und mehr Tipps.

- Coach lobt überraschend starke Züge, Serien guter Züge, Zurückkämpfen und sofortiges Fangen nach einem Fehler.
- Nach Fehlern Mutmacher statt nur Kritik, nach zwei Fehlern in Folge die 3-Fragen-Routine (Schach? Schlagen? Drohungen?).
- Zu jedem Zug ein passender „Merke“-Satz, dazu 10 allgemeine Schachweisheiten.
- Schlussworte mit Partie-Bilanz und Ermutigung für die nächste Partie.

## Beta 0.97.0 – 23.12.2026

Rechtliches aufgeräumt.

- Neu: Seite „Impressum & Datenschutz“ (Einstellungen > Über die App, Startseite unten, Startbildschirm, Konto erstellen). Anschrift und Kontakt-E-Mail kommen aus der Datei impressum.json (nicht in Git, nicht im Code).
- Zug-Bewertung mit eigenem Stil: Glanzzug (!!), Starker Zug (!), Bester Zug, Sehr guter Zug, Guter Zug, Theoriezug, Ungenauigkeit (?!), Fehler (?), Verpasste Chance ((?)), Grober Fehler (??). Neue Farben aus „Royal Luxury“ (Amethyst, Roségold, Gold, Jade …), keine Sondersymbole mehr.
- Englisch: „Puzzle rush“ heißt jetzt „Time challenge“.
- Texte ohne Hinweis auf andere Schach-Seiten beim Figuren-Drehen.

## Beta 0.96.0 – 23.12.2026

Online: Gegner sind jetzt immer da.

- Findet die Schnellsuche (oder eine offene Herausforderung) nach einigen Sekunden keinen Menschen, springt ein anderer Spieler mit ähnlicher Elo ein (640 Bot-Konten mit eigenem Namen, Land, Symbol, teils Profiltext und Lieblingseröffnung).
- Bots spielen wie Menschen: unterschiedlich lange Bedenkzeit (Eröffnung schnell, manchmal lange überlegen, in Zeitnot hektisch), Fehler passend zu ihrer Elo, spielen gern ihre Lieblingseröffnung, geben aussichtslose Partien auf, antworten auf Remis-Angebote, nehmen meist eine Revanche an und schreiben manchmal „Viel Glück!“ oder „Gut gespielt!“.
- Bot-Partien zählen für die Online-Elo wie normale Partien (Entscheidung 20.12.).
- Ein Bot verliert nicht auf Zeit, nur weil die App kurz zu war. Läuft die eigene Zeit ab, gewinnt der Bot.
- Nur Besitzer: Profil → Konto → „Online-Gegner (Bots)“: an/aus, Wartezeit (3–60 s), zählt für Elo.
- Server: supabase/023_bots.sql (einmal ausführen). Ganz entfernen: supabase/bots_entfernen.sql.

## Beta 0.95.0 – 21.12.2026

Neue Wahl für zwei Spieler am Tisch: Figuren drehen, Brett bleibt liegen.

- Neu: „Figuren drehen (Brett bleibt)“. Das Brett bleibt fest liegen (Weiß unten), aber ist die obere Seite am Zug, stehen ALLE Figuren auf dem Kopf. Danach wieder alle normal.
- Wählbar bei „Neue Partie“ (zu zweit) und im Partie-Menü, neben „Brett automatisch drehen“ und „Tischmodus“ (ganzes Brett dreht sich). Es ist immer nur eine der drei Arten an.

## Beta 0.94.0 – 20.12.2026

Tischmodus richtig: das ganze Brett dreht sich.

- Tischmodus (zu zweit, Handy liegt zwischen euch): Nach jedem Zug dreht sich das GANZE Brett um 180° zu der Person, die am Zug ist. Alle Figuren beider Farben und die Koordinaten stehen dann für sie richtig herum.
- Sanfter Übergang wie beim automatischen Drehen (Zug kurz zeigen, ausblenden, drehen, einblenden).
- Die obere Leiste (Name/Uhr) steht im Tischmodus für die Person gegenüber richtig herum.
- Knopf „Drehen“ schaltet im Tischmodus nur die 180°-Drehung um.

## Beta 0.93.0 – 20.12.2026

Erste Testversion für Freunde (Web-Link).

- Neu: „Rückmeldung geben“ auf der Startseite und im Profil. Art wählen (Fehler, Idee, Gefällt mir, Sonstiges), Text, freiwillig 1–5 Sterne. Geht auch als Gast ohne Konto.
- Rückmeldungen landen in Supabase (Tabelle feedback, SQL 022_feedback.sql). Niemand kann sie über die App lesen, nur im Supabase-Dashboard.
- Ohne Verbindung wird der Text in die Zwischenablage kopiert.

## Alpha 0.92.0 – 20.12.2026

Neuer Name ChessRegent und eindeutige Computer-Stufen.

### Neuer App-Name: ChessRegent
- Überall sichtbar umbenannt: Startseite, Logo-Schriftzug, Browser-Tab, Web-App, Android-Name, Zertifikate, Shop, Online, Karriere, PGN-Kopf, Lizenztexte, README.
- Rang X heißt jetzt „ChessRegent Legend“. Karriere-Titel heißen „CR-…“ (z. B. CR-Großmeister) statt „CV-…“.
- Logo-Bilder mit Schriftzug neu erzeugt (design/brand: logo-horizontal, logo-horizontal-dark, play-store-feature).
- Bewusst NICHT geändert, damit nichts verloren geht: App-ID de.chessverse.app, Paketname chessverse, Speicher-Schlüssel chessverse.*.v1. Alte Sicherungen („ChessVerse“) lassen sich weiter laden.

### Computer und Coach: jede Stufe mit eigenem Rang
- Computer: 300 Royal Holz, 600 Royal Eisen, 900 Royal Copper, 1200 Royal Bronze, 1450 Royal Silver, 1550 Royal Gold, 1750 Royal Platinum, 1850 Royal Emerald, 1950 Royal Diamond. Spielstärke unverändert.
- Neue Stufen-Abzeichen: Royal Holz (braun) und Royal Eisen (grau), die übrigen in der Form des jeweiligen Rangs.
- Coach: 100 Royal Holz, 300 Royal Eisen, 500 Royal Copper, 800 Royal Bronze, 1000 Royal Silver, 1200 Royal Gold, 1500 Royal Platinum, 1800 Royal Emerald, 2000 Royal Diamond.
- Royal Master, Royal Imperial und ChessRegent Legend gibt es nur online.
- Profil-Ränge: Kupfer kommt jetzt vor Bronze (Bronze ist eine Legierung aus Kupfer und Zinn): I Royal Copper (unter 1000, schlichter Rahmen), II Royal Bronze (1000–1199, gravierter Rahmen). Elo-Grenzen gleich.
- Test: test/level_names_test.dart.

### Startseite
- Statt „Computer-Elo“ steht dort jetzt „Online-Elo“ (oder „–“, solange es noch keine bestätigte Online-Elo gibt). Gegen den Computer gibt es seit 0.86 keine Elo.

## Alpha 0.91.0 – 20.12.2026

Anmelden mit Konto: E-Mail, Login-Name und Spielstand in der Cloud.

### Startbildschirm
- Beim ersten Start: „Konto erstellen“, „Anmelden“ oder „Als Gast spielen“. Als Gast bleibt alles wie bisher (Spielstand nur auf dem Gerät).
- Ohne Online-Server (ohne online.json) startet die App wie bisher direkt.

### Konto erstellen
- Login-Name (3–20 Zeichen: Buchstaben, Ziffern, _; eindeutig, wird live geprüft), E-Mail, Passwort (mind. 8 Zeichen, zweimal), Land, Spielstärke (Anfänger/Fortgeschritten/Erfahren), Farbe, Häkchen „mindestens 13 Jahre“.
- Ein Gast wird beim Registrieren zum Konto: gleiche Online-ID, Online-Wertung, Freunde und Clan bleiben.
- Der Login-Name wird auch Anzeigename (online und im Profil).

### Spielstand im Konto
- Alles aus der Datensicherung (Partien, Elo, Erfolge, Rätsel, Akademie, Einstellungen …) wird automatisch ins Konto gespeichert: alle 2 Minuten bei Änderungen und wenn die App in den Hintergrund geht. Dazu „Jetzt speichern“ im Profil.
- Anmelden auf einem neuen Gerät lädt den Spielstand aus dem Konto (Browser lädt danach kurz neu). Hat das Gerät schon eigene Partien, fragt die App, welcher Spielstand gelten soll. Vorher wird nichts überschrieben.
- Profil: neue Karte „Konto“ (Gast: Konto erstellen/Anmelden; mit Konto: Name, E-Mail, zuletzt gespeichert, Jetzt speichern, Abmelden).
- Passwort vergessen: kommt später (braucht einen eigenen Mail-Versand).

### Technik
- Neue SQL-Datei supabase/019_accounts.sql (profiles.username + skill, Funktion username_available, Tabelle cloud_saves nur für den Besitzer). Konto löschen löscht den Cloud-Spielstand mit.
- In Supabase muss „Confirm email“ aus sein (Authentication → Sign In / Providers → Email), sonst wartet jedes neue Konto auf eine Bestätigungs-Mail (Gratis-Mailversand: nur 2 Mails pro Stunde).
- Neue Dateien: lib/features/account/ (account_service, account_pages, account_card, page_reload_*), test/account_test.dart.

## Alpha 0.90.0 – 20.12.2026

Neuer Spielmodus: Räuberschach (auch Schlagschach oder Antichess genannt).

### Räuberschach
- Neu unter Spielen → Schachvarianten (dort mit Regel-Erklärung) und beim Einrichten jeder Partie als Schalter „Räuberschach“ neben Chess960.
- Gegen den Computer (alle 9 Stufen, eigene Räuberschach-Suche) und zu zweit am Gerät (mit Drehen, Tischmodus, Namen, Uhr wie gewohnt). Mit einem Coach nicht möglich, die Coaches kennen nur normales Schach.
- Regeln wie bei großen Schachseiten: Kannst du schlagen, MUSST du schlagen (bei mehreren Schlagzügen freie Wahl). Der König ist eine normale Figur: kein Schach, kein Matt, er darf geschlagen werden. Keine Rochade. Bauern dürfen auch in einen König umwandeln. Wer keine Figuren mehr hat oder nicht mehr ziehen kann, gewinnt.
- Über dem Brett steht in Gold „Schlagpflicht!“, sobald geschlagen werden muss. Das Brett lässt dann nur Schlagzüge zu.
- Partien werden gespeichert und lassen sich fortsetzen und nachspielen; im PGN steht [Variant "Antichess"]. Sie zählen nicht für Erfolge, Königsbriefe, Schatzkammer und die automatische Analyse (die kennt nur normales Schach).
- Computer denkt höchstens etwa 4 Sekunden pro Zug.
- Neue Dateien: lib/features/engine/antichess_engine.dart, lib/features/play/variants_page.dart, test/antichess_test.dart. web/engine_worker.js neu erzeugt.

## Alpha 0.89.0 – 19.12.2026

Drei Neuerungen: sanftes Drehen zu zweit, Coach mit Pfeilen und Gewinnchance, Eröffnungs-Karteikarten.

### Zu zweit am Gerät: Brett dreht sich sanft
- „Brett automatisch drehen“ gab es schon (an ab Werk). Neu: Nach dem Zug bleibt das Brett kurz stehen (ca. 0,35 s), damit man den Zug sieht. Dann blendet es weich aus, dreht sich zur Seite am Zug und blendet wieder ein. Vorher sprang es sofort um.
- Der Knopf „Drehen“ dreht weiterhin sofort.

### Coach: Pfeile und Gewinnchance (wie bei großen Schachseiten)
- Nach einer Ungenauigkeit oder einem Fehler zeigt ein grüner Pfeil auf dem Brett den besseren Zug. Bei Fehlern und groben Fehlern zeigt ein roter Pfeil die gefährliche Antwort des Coaches.
- Neuer Punkt „Gewinnchance“: z. B. „Vor deinem Zug etwa 52 %, jetzt etwa 5 %“. So sieht man in einer Zahl, wie viel ein Zug gekostet hat. Bei guten Zügen: „Deine Gewinnchance: etwa 60 %.“
- Neuer Punkt „Pfeile“ erklärt die Farben. Die Sprachausgabe liest ihn nicht vor.

### Eröffnungs-Karteikarten (Idee 3)
- Neu unter Lernen → Eröffnungs-Karteikarten und im Eröffnungslexikon („Als Karteikarte üben“).
- Eröffnungen lernen wie Vokabeln: Du spielst die Züge deiner Seite, die Gegenseite zieht von selbst. Falscher Zug: Der Coach sagt in Klartext, was richtig ist („Bauer von e2 nach e4“), ein grüner Pfeil zeigt ihn, du spielst ihn nach. „Weiß ich nicht – zeigen“ hilft sofort.
- 5 Fächer: Fach 1 heute, Fach 2 morgen, Fach 3 in 3 Tagen, Fach 4 in 7 Tagen, Fach 5 in 14 Tagen. Gewusst = ein Fach weiter, Fehler = zurück in Fach 1 und in derselben Übung noch einmal.
- Pro Übung alle fälligen Karten und höchstens 3 neue. Anfänger-Eröffnungen kommen zuerst. Eigene Zugfolgen aus dem Repertoire werden automatisch zu Karten.
- Gratis, gespeichert nur auf dem Gerät. Neue Dateien: lib/features/flashcards/*, test/updates_089_test.dart.

## Alpha 0.88.0 – 19.12.2026

Partieende mit Moment zum Hinschauen.

- Nach Matt, Patt oder Remis durch einen Zug bleibt das Brett 3,5 Sekunden stehen: Der letzte Zug ist markiert, bei Matt leuchtet der mattgesetzte König rot. Unten steht z. B. „Schachmatt · Tippen für das Ergebnis“ – antippen überspringt die Pause. Erst danach kommt das Ergebnis-Fenster. Gilt für alle Partien.
- Neue Sounds zum Partieende (selbst erzeugt, CC0): Sieg (aufsteigender Akkord), Niederlage (absteigende Töne), Remis.

## Alpha 0.87.1 – 19.12.2026

- Coach-Fehler behoben: Bei „Entwickle deine Figuren“ stand nur eine Gesamtzahl („Noch 4 Springer und Läufer …“), das ließ sich leicht falsch verstehen. Jetzt werden beide Figurenarten getrennt gezählt und mit Feldern genannt, z. B. „Noch auf dem Startfeld: 1 Springer (g1) und 2 Läufer (c1, f1).“ Mit Test.

## Alpha 0.87.0 – 19.12.2026

Coach Runde 3: verständlicher.

- Züge stehen im Coach jetzt in Klartext: „Springer von b1 nach c3“, „Läufer von c8 schlägt die Dame auf g4“, „kurze Rochade“ statt Kurzschrift wie „Sc3“.
- Jede Bewertung wird erklärt: „Ich stehe klar besser – so, als hätte ich 2 Bauern mehr“, dazu, wie viel dein Zug gekostet hat.
- Neuer Punkt „Was heißt das?“: erklärt das Symbol am Feld (Stern, Daumen, Ausrufezeichen, Fragezeichen, Kreuz).
- Stellungsbalken im Lernbereich: zeigt auf einen Blick, wer besser steht.

## Alpha 0.86.0 – 19.12.2026

Flüssiger spielen, ehrliche Coach-Stärke, keine Elo gegen den Computer – dazu Königsbriefe und Schatzkammer.

### Ruckeln behoben
- Mit Schachuhr hat die App die ganze Seite 10× pro Sekunde neu aufgebaut. Jetzt nur noch, wenn sich die angezeigte Zeit ändert (meist 1× pro Sekunde). Gemessen im Browser: Rechenlast während einer Uhr-Partie von ca. 88 % auf ca. 12 %.
- „Computer denkt nach“ und „Ich schaue mir deinen Zug an“ zeigen jetzt ruhige Punkte statt eines Lade-Kreises, der die Seite 60× pro Sekunde neu zeichnet. Gegen den Coach sank die Rechenlast beim Warten von ca. 90 % auf ca. 30 %.
- Das Brett hat eine eigene Zeichenebene und wird nicht mehr bei jeder Änderung daneben mitgezeichnet.
- Tipp: Die App am PC mit `--release` starten (siehe README), das ist im Browser deutlich schneller als der Entwicklermodus.

### Coach-Stärke stimmt überall
- Vorher bei Großmeister Henrik drei verschiedene Zahlen: 2350 (Profil), 1850 · Royal Emerald (Schild im Spiel) und 2000 (gewählte Stufe). Jetzt steht überall die gewählte Stärke, z. B. „2000 Elo · Royal Diamond“.
- Coaches starten mit einer wählbaren Stufe (Henrik 2350 → 2000, Amara 2050 → 2000). Coach-Karten zeigen „Spielt 100–2000 Elo“.
- Stufe 2000 spielt jetzt wirklich mit der stärksten Computerstufe (vorher nur Stufe 8).

### Keine Elo gegen den Computer
- Partien gegen Computer und Coaches zählen nie für die Elo (wie bei großen Schachseiten). Elo gibt es nur noch online.
- Der Schalter „Gewertete Partie“ ist weg. Zurücknehmen ist gegen den Computer immer erlaubt, Coach-Partien sind immer Trainingspartien.
- „Computer-Elo“ wird nicht mehr angezeigt (Spielen-Seite, Profil, Statistik, Ränge, Banner, Startseite). Alte Werte bleiben gespeichert, freigeschaltete Belohnungen bleiben.
- „Coach besiegt“ zählt nur, wenn du ohne Zurücknehmen, Korrektur und Hinweise gewinnst.

### Königsbriefe & Schatzkammer

Zwei neue Funktionen, die es so in kaum einer Schach-App gibt.

- **Königsbriefe (Revanche):** Hat dich ein Computergegner besiegt, kommt auf der Startseite ein versiegelter Brief an. Siegel antippen, Brief lesen, „Revanche annehmen“ startet die Partie mit denselben Einstellungen. Gewinnst du danach gegen dieselbe Stufe, zählt das als gelungene Revanche (Ehrenhalle). Briefe zu Niederlagen älter als 21 Tage verfallen, höchstens 3 offene Briefe. Trainerpartien und Spiele zu zweit zählen nicht. Zu finden auch unter Spielen → Königsbriefe.
- **Schatzkammer der Glanzzüge:** Sammelt deine besten Züge aus allen Partien: Diamant (brillanter Zug), Goldmünze (hervorragender Zug), Rubin (dein Mattzug, auch ohne Analyse). Jeder Glanzzug ist eine Bildkarte im Royal-Design. „Als Bild teilen“ öffnet auf dem Handy das Teilen-Menü (WhatsApp, Instagram …), am PC wird das Bild heruntergeladen. Zu finden unter Lernen → Schatzkammer und auf der Startseite.
- Neue Dateien: lib/features/rivals/*, lib/features/treasury/*, test/koenigsbriefe_schatzkammer_test.dart. Kleine Ergänzungen in main.dart, home_page.dart, learn_page.dart, play_page.dart.

## Alpha 0.85.0 – 19.12.2026

Coach wie ein echter Trainer (Runde 2).

- Jeder deiner Züge wird klar eingeordnet und angesagt: „Bester Zug!“, „Guter Zug“, „Ungenauigkeit – besser wäre …“, „Das war ein Fehler! Besser wäre …“, „Grober Fehler!“. Dazu ein farbiges Symbol am Zielfeld auf dem Brett.
- Nach jedem Coach-Zug sagt der Coach an, was er gespielt hat und was du jetzt tun solltest („Jetzt du: …“, z. B. bedrohte Figur retten, Figuren entwickeln, Rochade, taktische Chance suchen).
- „Zug korrigieren“ erscheint jetzt schon bei jedem Fehler, nicht nur bei groben Fehlern.
- Die Stimme liest Bewertung, Gefahr und bessere Alternative vor. Die Ansage nach dem Coach-Zug wird angehängt und schneidet nichts mehr ab.
- Der Knopf im Trainerbereich startet jetzt eine Trainingspartie mit allen Hilfen (vorher eine gewertete Partie ohne Hilfen, deshalb blieb der Coach dort stumm).

## Alpha 0.84.0 – 18.12.2026

Handy-Brett größer.

- Hochformat (Handy): Das Brett nutzt jetzt fast die volle Bildschirmbreite (nur 2 px Rand je Seite statt 4). Vorher wurde es auf vielen Handys durch die Höhe kleiner gerechnet, weil Knöpfe und Zugverlauf mit eingeplant waren. Jetzt bleiben nur Status und beide Spielerzeilen fest sichtbar, Knöpfe und Zugverlauf darunter lassen sich bei Bedarf scrollen.
- Gilt für Partien, Coach, Lernen, Rätsel und Online-Partien. Goldrahmen um das Brett auf dem Handy etwas schmaler.
- PC und Querformat unverändert.

## Alpha 0.83.0 – 17.12.2026

Merkzettel-Update (ohne Coach, Punkt 4 „adaptive Rätsel“ bewusst später).

- Zu zweit am Gerät: neuer **Tischmodus**. Das Handy liegt zwischen zwei gegenüber sitzenden Spielern, nur die Figuren der oberen Seite werden um 180° gedreht. Brett, Koordinaten und Felder bleiben unverändert. Schaltbar beim Start und während der Partie (schließt „Brett automatisch drehen“ aus).
- Computer-Stufen: letzte Bezeichnungen wie „Vereinsspieler“ oder „Experte“ entfernt. Stufen und Coach-Stärken heißen jetzt nach Elo und Royal-Rang (z. B. „1200 Elo · Royal Silver“).
- Rätsel: Erklärungsfeld (am PC neben dem Brett, am Handy nach dem Lösen). Lösung Schritt für Schritt mit Begründung, Antworten des Gegners, Ergebnis; bei falschen Zügen sofort der Grund (ohne die Lösung zu verraten); „Warum nicht …?“ für eigene Fehlversuche und naheliegende Alternativen; taktische Motive (Gabel, Fesselung, Spieß, Abzug, Doppelschach, Matt-Bilder) erklärt.
- Partienanalyse: Fehler eindeutig zugeordnet. Namen und Farbe bei jedem Fehler, getrennte Fehlerzahlen je Spieler, „Dein Fehler“ / „Fehler des Gegners – Chance für dich“, eigener Abschnitt für die Fehler des Gegners. Lokale Partien zeigen die eingegebenen Namen.
- Bewertungsgraph: Punkte anklickbar (Fehler „rasten ein“), Sprung aktualisiert Brett, Zugliste, Bewertung und Erklärung. Fehler nach Schwere markiert (eigene gefüllt, Gegner als Ring), Legende und Zeile mit Zug, Spieler, Einstufung und Bewertung.
- Analyse schneller: erst ein schneller Blick (ca. 3× schneller als bisher), dann schrittweise genauer (Stufe 1–3). Jede Stufe kann abgebrochen werden, das bisherige Ergebnis bleibt.

## Alpha 0.82.0 – 17.12.2026

Coach-Update.

- Spielen: „Computer“ und „Coach“ sind jetzt getrennte Gegner. Der Computer hat keine Personennamen mehr, sondern Rangbezeichnungen mit Elo (Anfänger 300 … Meisteranwärter 1950).
- Coach: jeder Trainer auf 9 Elo-Stufen spielbar (100–2000), Auswahl vor jeder Partie (wird gemerkt). Persönlichkeit bleibt, Spielstärke passt sich an.
- Neue Einsteiger-Coaches: Emma (100–300) und Sophie (500–700); Leo jetzt 300–500.
- Live-Kommentare auf Basis der Engine-Bewertung: Was hat dein Zug bewirkt, welche Gefahr entsteht (z. B. „Ich kann jetzt deine Dame auf g4 schlagen“), welcher Zug wäre besser und warum, Strategie-Hinweise (frühe Dame, Königssicherheit, Doppelbauern, Springer am Rand).
- Der Coach erklärt seine eigenen Züge (Entwicklung, Rochade, Angriff, Gabel, Schach).
- Hinweise in 4 Stufen: kleiner Tipp, Figur markieren, konkreter Zug mit Pfeil, Lösung.
- Bei Fehlern: „Überdenke deinen Zug!“ mit Zug korrigieren / Hinweis / Weiterspielen (nur in ungewerteten Trainingspartien).
- Lernbereich neben dem Brett (PC) bzw. unter dem Brett (Handy) mit farbigen Stichpunkten, Stimme an/aus, Lautstärke, Überspringen.
- Persönliches Lernen: Der Coach merkt sich wiederkehrende Schwächen und nennt deinen Lernfokus.
- Sprachausgabe: zuverlässiger in Chrome (Ansagen gingen nach „Abbrechen“ verloren, lange Texte brachen ab), eigene Stimme je Coach, sofern der Browser mehrere hat.
- Gewertete Coach-Partien: keine Hinweise, keine Bewertung von Zügen.
- Engine im Hintergrund rechnet jetzt auch Trainer-Stufen exakt (Worker neu erzeugt).

## Alpha 0.81.0 – 16.12.2026
- Einstellungen → Online-Konto: Knopf „Online-Konto löschen“ mit Sicherheitsfrage (Pflicht für Google Play). Lokale Partien und Fortschritt bleiben.
- supabase/018_delete_account.sql: delete_my_account() löscht Konto, Profil, Freunde, Nachrichten, Wertungen; Clan-Anführung geht weiter; Partien bleiben für Gegner.

## Alpha 0.80.1 – 16.12.2026
- Shop ist jetzt ein eigener Bereich in der unteren Hauptleiste (statt im Profil-Menü).

## Alpha 0.80.0 – 16.12.2026 (Shop)
- Neuer Shop (Profil → Shop): Premium Monat 3,99 € / Jahr 29,99 €, Designpakete Gala und Juwelen (je 1,99 €, zusammen 2,99 €), freiwillige Unterstützung 0,99 € / 4,99 €.
- Fair: nur Optik, Unterstützer-Abzeichen und künftige Premium-Extras. Was gratis war, bleibt gratis. Keine Zufallsboxen.
- Vier neue Shop-Bretter (Gala-Nacht, Champagner, Amethyst, Obsidian), in der Personalisierung mit Schloss. Läuft ein Abo ab, gilt wieder das Standardbrett.
- Testmodus: Käufe werden nur simuliert, nichts wird abgebucht. Echte Zahlung (Google Play / Web) folgt vor dem Store-Start.
- supabase/017_shop.sql: Tabelle purchases, App darf nur eigene Käufe lesen, eintragen nur der Server (Schutz vor gefälschten Käufen).
- Käufe sind absichtlich NICHT in der Datensicherung (sonst fälschbar).

## Alpha 0.79.0 – 16.12.2026 (Abschluss „Nächstes Update“)
- Gesamttest: 328 automatische Tests grün, Klick-Rundgang über alle Bereiche auf Deutsch und Englisch ohne Fehler.
- Dokumentation: docs/naechstes-update.md (behobene Fehler, neue Funktionen, was geprüft wurde, Grenzen).
- Test-Anpassung Einstellungen (längere Ton-Sektion).

## Alpha 0.78.0 – 16.12.2026 (Trainer)
- 7 Trainer mit eigenem Porträt (selbst gezeichnete Vektor-Porträts in einem einheitlichen Stil, keine fremden Bilder): Coach Leo (Einsteiger), Meisterin Vera (Taktik), Professor Bruno (Strategie), Nika (Angriff), Ole (Verteidigung), Dr. Amara (Eröffnungen), Großmeister Henrik (Endspiel).
- Jeder Trainer hat Name, Charakter, Elo, Spielstil, Spezialgebiet, Art zu sprechen und eine Herausforderung („Besiege … in einer gewerteten Partie“, wird gespeichert).
- Trainer als Gegner: Auswahl in „Neue Partie“ oder direkt auf der Trainer-Seite. Sie kommentieren die Partie (Begrüßung, Schach, Schlagen, Ende) in einer Sprechblase. In gewerteten Partien keine Tipps; in freien Partien gibt es den Knopf „Tipp“.
- Trainer als Begleiter: Lieblingstrainer mit Profilkarte, passendes Training zum Spezialgebiet, Trainer-Kommentar im Analyse-Bericht zu deinem häufigsten Fehler.
- Trainerstimme: Sprachausgabe des Browsers (kostenlos, ohne Dienst), je Trainer eigene Tonhöhe und Tempo, an/aus und Lautstärke in den Einstellungen, Überspringen-Knopf. Der Text erscheint immer, auch ohne Ton. Die Stimme läuft nebenbei und bremst nichts aus.
- 4 neue Tests.

## Alpha 0.77.0 – 16.12.2026 (Neue Computer-Gegner)
- Die 9 Stufen sind jetzt Gegner mit Namen und Charakter: Lotte (Die Neugierige), Max (Der Draufgänger), Ella (Die Schnäppchenjägerin), Jonas (Der Solide), Mira (Die Strategin), Theo (Der Angreifer), Sofia (Die Rechenkünstlerin), Viktor (Der Meisterschüler), Nova (Die Maschine). Elo-Angabe bleibt bei jeder Stufe sichtbar.
- Gleichmäßigere Spielstärke: Statt völlig zufälliger Züge machen die unteren Stufen „Ausrutscher“, die ihnen selbst noch vernünftig erscheinen (höchstens 2,5 Bauern schlechter aus ihrer Sicht). Kein Wechsel mehr zwischen perfekten und absurden Zügen.
- Stufe 2 rechnet jetzt 2, Stufe 3 jetzt 3 Halbzüge. Reihenfolge per Selbstspiel geprüft (jede Stufe schlägt die darunter klar). Elo-Werte Stufe 2/3 leicht angepasst (600/900).
- Engine-Worker neu erzeugt.

## Alpha 0.76.0 – 16.12.2026 (Tagesrätsel passend zur Elo)
- Das Tagesrätsel richtet sich nach deiner Spielstärke (Computer-Elo ab 5 Partien, sonst Einstufungstest, sonst Rätsel-Wertung): unter 900 Matt in 1 und einfache Schläge, bis 1400 Kombinationen über 2–3 Züge, bis 1800 längere Varianten, darüber die schwersten Aufgaben.
- Der Computer antwortet weiter auf deine Züge.
- Mehrere richtige Lösungen: Jedes Matt zählt, auch auf einem anderen Weg als vorgesehen.
- Rätsel-Übersicht zeigt, welche Stufe gerade für dich gilt.
- 1 neuer Test.

## Alpha 0.75.0 – 16.12.2026 (Analyse neu)
- Neue Einstufungen: Brillant, Hervorragend, Bester Zug, Sehr guter Zug, Guter Zug, Eröffnungszug, Ungenauigkeit, Fehler, Verpasste Chance, Grober Fehler. Jede mit kurzer Erklärung.
- Züge in einfachen Worten mit Notation in Klammern, z. B. „Springer nach f3 (Sf3)“. Taktische Motive (Gabel, Fesselung, Spieß, Abzug, Doppelschach, Grundreihenmatt) werden erklärt.
- Brett: Pfeil für den besten Zug, Pfeil und Farbfeld für Fehler, Bewertungsbalken unter der Übersicht.
- Neuer Bericht für dich: Genauigkeit, Zahl der Fehler, übersehene Matts und verpasstes Material, Schlüsselmomente, Liste deiner Fehler (antippen springt hin), persönliche Zusammenfassung mit Tipp.
- „Fehler üben“: Die Fehler der Partie werden zu Übungsaufgaben.
- Eröffnungszüge werden aus der Bibliothek erkannt.
- 1 neuer Test, Tests angepasst.

## Alpha 0.74.0 – 16.12.2026 (Schnellere Analyse)
- Zwei Stufen: zuerst eine schnelle Analyse (etwa 0,15 s je Stellung), danach rechnet die App im Hintergrund gründlich nach (0,7 s) und ersetzt das Ergebnis. Beide Stufen auch per Knopf „Schnell“ / „Gründlich“.
- Schon während der Rechnung erscheint der Bewertungsverlauf Zug für Zug.
- Gleiche Stellungen werden nie doppelt gerechnet: Speicher für bis zu 4.000 bewertete Stellungen, bleibt nach Neustart erhalten. Fertige Analysen bleiben gespeichert.
- Fortschritt mit Prozent, „Prüfe Zug X (Y von Z Halbzügen)“, geschätzter Restzeit und Abbrechen-Knopf.
- Die Engine rechnet weiter im Hintergrund (Web Worker), die Oberfläche bleibt flüssig.
- 2 neue Tests.

## Alpha 0.73.0 – 16.12.2026 (Einstufungstest neu)
- Einstufungstest: nur noch 2 kurze Wissensfragen, dazu 10 Aufgaben am Brett (Matt, Taktik, Vorausrechnen über mehrere Züge), von etwa 600 bis 1800 Rätsel-Wertung steigend.
- Ergebnis = geschätzte Spielstärke in Elo plus empfohlener Lernpfad. Bei Matt-Aufgaben zählt jedes Matt.
- Der Test gilt nur einmal: danach grüner Haken und „Status: Abgeschlossen“, das Ergebnis bleibt dauerhaft gespeichert. Eine Wiederholung ist nur Übung und ändert weder Ergebnis noch Elo.
- 3 neue Tests.

## Alpha 0.72.0 – 16.12.2026 (Faire Regeln)
- Gegen den Computer wählst du vor der Partie „Gewertete Partie“ (Standard) oder freie Partie. Gewertet: kein Zurücknehmen, keine Hilfen, zählt für die Computer-Elo. Frei: Zurücknehmen erlaubt, zählt nicht.
- Aufgeben ist während der ganzen Partie erreichbar, fragt nach, zählt als Niederlage und steht im Verlauf.
- Remis-Regeln nach FIDE: dreifache Wiederholung und 50-Züge-Regel kann man mit „Remis fordern“ beanspruchen, fünffache Wiederholung und 75-Züge-Regel beenden die Partie automatisch. Patt und tote Stellung wie bisher.
- Zeit abgelaufen: Remis nur noch, wenn der Gegner mit keiner Zugfolge mattsetzen kann (vorher zu großzügig).
- 7 neue Tests, 317 Tests grün.

## Alpha 0.71.0 – 16.12.2026 (Profil & Namen)
- Fehler behoben: Der eigene Name fiel auf „Player“ zurück. Der Name wird jetzt überall gleich angezeigt, beim Online-Profil mitgespeichert und nach einem Neustart oder Speicherverlust aus dem Online-Profil wiederhergestellt. Leere Eingaben überschreiben ihn nicht.
- Profil: Elo ohne Fragezeichen. Getrennte Anzeige von Online-Elo und Computer-Elo, dazu „Status: Vorläufige Wertung – deine Spielstärke wird noch ermittelt (noch N Partien)“ oder der Computer-Rang.
- „Unranked“ heißt jetzt „Noch kein Online-Rang“.
- 3 neue Tests (Name), 311 Tests grün.

## Alpha 0.70.0 – 16.12.2026 (Royal Progression Update)
- Abschluss der Reihe 0.61–0.70: Mobile Board, 2 Spieler an einem Gerät, Glicko-Elo, Statistik, 20 Erfolge, 10 Ränge, Banner, Logo, Qualität.
- Neue Karte „Royal Progression“ auf Home: Rang, Weg zum nächsten Rang, Erfolge und Banner-Edition, mit Knöpfen zu Rängen, Erfolgen und Banner.
- Home zeigt die Computer-Elo jetzt eindeutig als „Computer-Elo“.
- Dokumentation der Entscheidungen: docs/royal-progression.md.
- Gesamtprüfung: 308 Tests grün, Klick-Rundgang Deutsch + Englisch ohne Fehler.
- 2 neue Tests.

## Alpha 0.69.0 – 14.12.2026 (Quality & Performance Update)
- Computer-Stufen kalibriert: Selbstspiel benachbarter Stufen (je 24 Partien, 12 Eröffnungen, Farbwechsel). Neue Werte: 300, 650, 950, 1200, 1450, 1550, 1750, 1850, 1950. Entscheidung: Selbstspiel-Abstände gestaucht (übertreiben gegenüber Menschen), Anker Stufe 1 = 300. Bisherige Wertungen bleiben, nur neue Partien nutzen die neuen Werte.
- „Neue Partie“ zeigt bei jeder Stufe „ca. … Elo“ mit Rang-Abzeichen.
- Datensicherung (Einstellungen): alle Spielstände als Text kopieren und wieder einspielen. Prüft die Sicherung vor dem Einspielen, fragt nach, nie mit Online-Anmeldung. Gleiches Format ist für spätere Cloud-Speicherung gedacht.
- Erfolge kompakter: 6 Serien-Karten (Partien, Siege, Online-Serie, Spielzeit, Treue, Online-Elo) statt 20 einzelner Karten. Tipp auf eine Medaille zeigt Details.
- Klick-Rundgang über alle Bereiche (Deutsch + Englisch, rund 1.800 Seiten): 0 Fehler.
- 4 neue Tests.

## Alpha 0.68.0 – 14.12.2026 (Branding & App Icon Update)
- Neues eigenes Zeichen „Kronen-Turm“: flacher Art-Déco-Turm mit Krone und ausgeschnittener Raute, im achteckigen Goldrahmen. Schwarz + Champagner-Gold, Elfenbein nur als kleiner Akzent. Kein 3D, kein Glanz.
- Aus geraden Formen gebaut, damit es auch in 16 px (Browser-Tab) erkennbar bleibt.
- Neue App-Symbole: Web/PWA (192, 512, maskable), Favicon, Android-Launcher (alle Dichten).
- Store-Dateien in design/brand/: App-Store-Symbol 1024 (ohne Transparenz), Play-Store-Symbol 512, Play-Store-Grafik 1024×500, Logo quer (hell/dunkel), Zeichen als SVG und PNG, Kontrollbild kleiner Größen.
- Schriftzug CHESSVERSE in Versalien, weit gesperrt (Art Déco).
- In der App: Logo + Schriftzug oben auf Home, Logo auf der Lizenzseite.
- Erzeugt mit tool/make_icons.py (eine Quelle für alle Größen).
- 1 neuer Test.

## Alpha 0.67.0 – 14.12.2026 (Royal Banner Update)
- Royal Banner oben im Profil: Name, Elo, Rang, Rang-Abzeichen und bis zu 3 ausgewählte Erfolge.
- 10 Kollektionen mit eigenem Muster (nicht nur Farbe): Royal Luxury (Golddiagonalen), Classic Chess (Schachbrett), Vintage Chess Club (Filz + Brettkante), Art Déco (Fächer + Stufen), Modern E-Sport (Schrägleisten + Waben), Obsidian (Splitter), Emerald (Rautengitter + Smaragde), Crystal (Facetten), Imperial (Lilienmuster + Bordüre), Legend (Strahlen + Sterne).
- Rahmen je Rang: Bronze schlicht, Kupfer graviert, Silber elegant, Gold ornamentiert, Platin Metall mit Nieten, Smaragd-Akzente, Kristall-Ecken, Obsidian mit violetten Ornamenten, Imperial mit Wappen, Legend mit Krone.
- Editionen nach Erfolgen: 0 Standard, 5 Rare, 10 Epic, 15 Legendary, 20 Mythic (immer edlere Ecken).
- Schachmotive (König, Dame, Turm, Läufer, Springer, Bauer) und Wappen (Turm, Ritter, Löwe, Krone).
- Banner-Editor: nur Freigeschaltetes wählbar, Gesperrtes zeigt die Bedingung. Speichert sofort.
- Auch mit niedriger Elo gibt es schöne Banner: Kollektionen, Motive und Wappen kommen vor allem über Spielen, Siege, Serien und Erfolge. Nur „Legend“ braucht den Legend-Rang oder alle 20 Erfolge.
- Rahmen bleiben nach einem Rangabstieg erhalten (höchster je erreichter Rang). Keine Animationen, keine Profilbilder.
- Gespeichert als JSON (chessverse.banner.v1), bereit für spätere Cloud-Speicherung.
- Profilkarte ohne doppelten Namen (steht jetzt im Banner).
- 8 neue Tests.

## Alpha 0.66.0 – 14.12.2026 (Royal Rank Update)
- Zehn Royal-Ränge: I Royal Bronze (unter 1000), II Copper, III Silver, IV Gold, V Platinum, VI Emerald, VII Diamond, VIII Master, IX Imperial, X ChessVerse Legend (ab 2600).
- Jede Wertung (Bullet, Blitz, Rapid, Computer) hat ihren eigenen Rang. Vorläufige Wertungen (unter 10 Partien oder unsicher) haben noch keinen Rang.
- Öffentlicher Profilrang = höchster bestätigter Online-Rang. Der Computer-Rang wird getrennt gezeigt.
- Eigenes Abzeichen je Rang (Schild, Platinplatte, Smaragd, Kristall, Obsidian, Wappen, Krone), nicht nur andere Farben.
- Neue Seite „Ränge“ (Profil-Menü und Tipp auf den Rang im Profilkopf): Rang je Wertung, Fortschritt zum nächsten Rang, alle zehn Ränge mit Belohnung.
- Belohnungen (Banner-Rahmen ab 0.67) zählen nach dem höchsten je bestätigten Rang und bleiben nach einem Abstieg erhalten. Entscheidung: Computer zählt dafür mit, damit sie auch offline erreichbar sind.
- Rang-Abzeichen in den Elo-Kacheln und in der Statistik („noch X bis …“).
- 6 neue Tests.

## Alpha 0.65.0 – 14.12.2026 (Achievement Update)
- 20 Royal Achievements: First Move, Rising Player, Chess Veteran, Royal Warrior, Eternal Player, First Victory, Victory Hunter, Champion, Conqueror, Unstoppable, Dedicated Mind, Chess Enthusiast, True Passion, Royal Loyalty, Loyal Knight, Eternal Loyalty, Golden Mind, Diamond Mind, Imperial Mind, Living Legend.
- Dauerhaft gespeichert mit Datum. Einmal freigeschaltet, bleibt ein Erfolg, auch wenn die Elo später sinkt. Alles kostenlos, nichts käuflich.
- Seltenheit je Erfolg (Gewöhnlich bis Mythisch) mit eigener Farbe; Fortschrittsbalken für noch offene Erfolge.
- Neuer Erfolg erscheint direkt im Partie-Ende-Fenster.
- Bereits Erreichtes aus älteren Versionen wird beim Start freigeschaltet.
- Die bisherigen Abzeichen und Tagesziele bleiben (unter „Weitere Abzeichen“).
- Entscheidungen: „Partien“/„Siege“ = Computer + online; zu zweit zählt für Spielzeit und Treueserien. „Bestätigte Online-Elo“ = bestätigter Rekord in Bullet, Blitz oder Rapid. Unstoppable = 10 gewertete Online-Siege in Folge.
- 5 neue Tests.

## Alpha 0.64.0 – 14.12.2026 (Statistics Update)
- Statistik: neuer Bereich „Elo-Wertungen“ mit allen vier Wertungen, Verlauf als Kurve je Kategorie, Rekord, gewonnene und verlorene Elo-Punkte, bester Sieg und die letzten Partien mit Plus/Minus. Antippen einer Wertung im Profil öffnet direkt deren Verlauf.
- Neuer Bereich „Aktivität“: Spielzeit, Tages-Serie (aktuell und beste), Partien, Siege, Partien zu zweit (getrennt), Online-Siege in Folge.
- Spielzeit wird jetzt am Brett gemessen (ohne Pausen, Menüs zählen nicht). Ältere Partien: Schätzung höchstens 45 Minuten.
- Dauerhafte Zähler (bleiben auch nach mehr als 500 Partien): Partien, Siege, Spielzeit, Spieltage, Online-Siegesserie. Jede Partie zählt nur einmal.
- Gültige Partie = mindestens ein Zug je Seite (zählt für Serien und später für Erfolge).
- Entscheidung: Partien zu zweit zählen für Spielzeit und Tages-Serie, aber getrennt von „Partien“ und „Siege“.
- 7 neue Tests.

## Alpha 0.63.0 – 14.12.2026 (Glicko Rating Update)
- Neue Wertung nach dem Glicko-System (Glicko-1, wie Chess.com im Prinzip). Vier getrennte Wertungen: Bullet, Blitz, Rapid (online) und Computer. Start 1200 mit Unsicherheit 350.
- Berücksichtigt eigene und gegnerische Elo, das Ergebnis, die Unsicherheit (RD) und Pausen (RD wächst um 11 pro Tag ohne Partie, höchstens 350).
- Vorläufig (mit „?“) bei weniger als 10 Partien oder RD über 150. Persönlicher Rekord nur aus bestätigten Wertungen.
- Elo-Verlauf je Kategorie mit Plus/Minus pro Partie. Profil zeigt alle vier Wertungen.
- Keine Elo für Partien zu zweit. Gegen den Computer wird eine Partie ungewertet, sobald ein Zug zurückgenommen wird (Hinweis „Ungewertet“).
- Jede Partie wird nur einmal gewertet (Partie-ID).
- Online rechnet jetzt der Server (supabase/016_glicko.sql): Kategorie nach Bedenkzeit (Grundzeit + 40 × Inkrement: unter 3 Min. Bullet, unter 10 Min. Blitz, sonst Rapid; Fernschach = Rapid).
- Alte Computer-Partien werden beim ersten Start einmal nach Glicko nachgerechnet. Statistiken bleiben erhalten. Die alte „ChessVerse-Wertung“ wird nicht mehr angezeigt.
- Entscheidungen: kleinste RD 45, Computer-Stufen feste Werte 400–2100 mit RD 60 (Feinabgleich in 0.69).
- 9 neue Tests (u. a. Rechenbeispiel aus Glickmans Artikel), Server mit Testdatenbank geprüft.

## Alpha 0.62.0 – 14.12.2026 (Local Multiplayer Update)
- Zu zweit an einem Gerät: eigene Spielernamen für Weiß und Schwarz (werden fürs nächste Mal gemerkt).
- Brett dreht sich nach jedem Zug automatisch um 180 Grad (abschaltbar beim Einrichten und während der Partie unter „Mehr“).
- Zurücknehmen lässt sich beim Einrichten erlauben oder verbieten.
- Neu: „Remis“ (die andere Seite nimmt an oder lehnt ab), „Aufgeben“ (auch gegen den Computer) und „Revanche“ (Farben getauscht).
- Spielstand mit Namen und Drehung wird gespeichert und lässt sich fortsetzen. Uhr frei wählbar oder ohne Zeitlimit, offline spielbar, keine Wertung.
- „Neue Partie“ steht jetzt unter „Mehr“.
- 5 neue Tests.

## Alpha 0.61.0 – 14.12.2026 (Mobile Board Update)
- Handy hochkant: Das Brett nutzt fast die ganze Bildschirmbreite, ohne seitliche Ränder. Es bleibt immer quadratisch.
- Spielerzeilen sind kompakter; die Uhr steht in derselben Zeile wie der Name.
- Kleinere Knöpfe unter dem Brett (Symbol mit kurzer Beschriftung).
- Zugverlauf zum Ausklappen (Listen-Knopf neben der Zugzeile).
- Handy quer, Tablet und PC: Brett links in voller Höhe, rechts Status, Zugliste und Knöpfe. Bei wenig Höhe stehen die Spieler rechts in der Seitenleiste.
- Rätsel und Online-Partien nutzen auf dem Handy ebenfalls die volle Breite.
- Schmalerer Goldrahmen auf kleinen Brettern. Koordinaten stehen weiterhin in den Feldern.
- 2 neue Tests (Handy hoch und quer).

## Alpha 0.60.0 – 12.12.2026 (Kleinigkeiten)
- Englisch: Der Standardname „Spieler“ erscheint auf Englisch jetzt als „Player“ (Profil, Symbol, Wettkampf-Tabelle, Zertifikat). Eigene Namen bleiben, wie sie sind.
- Analyse: Die Fehlerzahlen von Weiß und Schwarz kleben nicht mehr aneinander (mehr Abstand, vor allem bei großer Schrift).
- Neuer Test.

## Alpha 0.59.0 – 12.12.2026 (Große Schrift 2)
- Statistik: Auf schmalen Bildschirmen (oder mit großer Schrift) stehen die Karten „Gegen Computer“ und „Zu zweit“ untereinander statt gequetscht nebeneinander.
- Freunde: Der Hinzufügen-Knopf ist jetzt ein Symbol, damit das Feld „Freundescode“ auch mit großer Schrift ganz lesbar bleibt.

## Alpha 0.58.0 – 12.12.2026 (Große Schrift)
- Mit Schriftgröße „Sehr groß“ alle Bereiche durchgeklickt (Rundgang ohne Fehler).
- Fehler behoben: Lange Wörter in großen Überschriften wurden mitten im Wort getrennt (z. B. „Schachakade-mie“). Passt ein Wort nicht in die Breite, wird die Überschrift jetzt etwas kleiner.
- Neue Partie: Der Name der Computer-Stufe („Gelegenheitsspieler“) wurde bei großer Schrift abgeschnitten; er passt sich jetzt an.

## Alpha 0.57.0 – 12.12.2026 (Sicherheitsfragen 2)
- Turnier unter Freunden: „Absagen“ beendete das Turnier sofort für alle. Jetzt kommt vorher eine Sicherheitsfrage. Die Kopf-Karte zeigt einen Pokal (golden, wenn das Turnier fertig ist).
- Wettkampfzentrum: „Turnier beenden (Rest verloren)“ fragt jetzt erst nach.
- Trainer: Erreichte Wochenziele bekommen einen goldenen Haken.

## Alpha 0.56.0 – 12.12.2026 (Tagesziele klarer)
- Tagesziele: Oben rechts stand nur „🔥 0 Tage“, während die Startseite gleichzeitig „3 Tage Serie“ zeigte – das sah wie ein Fehler aus. Es sind zwei verschiedene Serien: Jetzt steht dort „Ziel-Serie“ (Tage in Folge mit allen Tageszielen, Erklärung beim Darüberfahren).
- Tagesziele haben einen goldenen Fortschrittsbalken.

## Alpha 0.55.0 – 12.12.2026 (Sicherheitsfragen)
- Fehler behoben: „Clan verlassen“ wirkte sofort ohne Nachfrage – als letztes Mitglied wurde der Clan dabei aufgelöst. Jetzt kommt vorher eine Sicherheitsfrage (mit Hinweis, wenn der Clan aufgelöst wird).
- „Freund entfernen“ fragt jetzt ebenfalls erst nach.
- Alle Sicherheitsfragen (Clan-Verwaltung, Zugfolge löschen, Karriere neu beginnen) haben jetzt das einheitliche goldene Fenster mit Symbol.
- Zwei neue Tests dafür.

## Alpha 0.54.0 – 12.12.2026 (Feinschliff: kleine Handys)
- Auf kleinen Handys (360 px breit) geprüft: Startseite, Spielen, Partie, Online-Partie, Rätsel, Lobby, Profil, Lernen, Akademie, Trainer, Karriere, Wettkampf, Bibliothek.
- Startseite: Kennzahlen (Wertung, Level, Serie) haben etwas mehr Abstand zum Rand.
- Profil-Bilanz: „Computer“ statt „Gegen Computer“, damit nichts abgeschnitten wird.
- Bibliothek: Auf dem Handy steht das kleine Brett der Eröffnung des Tages jetzt neben dem Titel statt groß darunter.

## Alpha 0.53.0 – 12.12.2026 (Feinschliff: Laptop-Bildschirm)
- Fehler behoben: Auf typischen Laptop-Bildschirmen (1366×768, 1280×720) war in der Partie gegen den Computer die untere Spielerleiste mit deiner Uhr abgeschnitten. Das Brett wird jetzt etwas kleiner, alles passt.
- Online-Statistik: Bilanz jetzt mit Sieg/Remis/Niederlage-Balken.
- Karriere: Überschrift „Karrierewelt“ auf Deutsch (auf Englisch weiter „Career World“).

## Alpha 0.52.0 – 12.12.2026 (Design: Eingabefelder, Clan)
- Alle Eingabefelder (Suche, Freundescode, Profil, Chat, Clan) sehen jetzt gleich aus: abgerundet, leicht gefüllt, beim Tippen mit Goldrand.
- Auswahl-Chips und Umriss-Knöpfe haben einen dezenten Goldrand statt eines harten weißen Rands.
- Clan-Seite: große Kopf-Karte mit Clan-Wappen in Clanfarbe, Mitgliederzahl, Ø-Wertung und Partien; Chat, Duelle und Bearbeiten direkt darin.
- Freundescode-Feld: kürzere Beschriftung, die auf dem Handy nicht mehr abgeschnitten wird.

## Alpha 0.51.0 – 12.12.2026 (Design: Rätsel, Statistik, Verlauf)
- Rätsel-Übersicht neu: große Kopf-Karte mit dem Brett des Tagesrätsels, Wertung, gelösten Rätseln, Tages-Serie und goldenem Knopf „Tagesrätsel lösen“ (danach „Training starten“). Rekorde in einer Zeile, Bereiche als Kacheln (am Breitbild nebeneinander), Matt-Aufgaben und Motive als Karten mit Symbol.
- Statistik: Ergebnisse je Computer-Stufe jetzt mit Sieg/Remis/Niederlage-Balken; die Karten „Gegen Computer“ und „Zu zweit“ sind gleich hoch.
- Partieverlauf: Filter „Alle / Computer / Zu zweit / Online“ mit Anzahl (erscheint, sobald es mehr als eine Spielart gibt).
- Neuer Test für den Verlaufs-Filter.

## Alpha 0.50.0 – 12.12.2026 (Fehler: Online in „Neue Partie“)
- Fehler behoben: In „Neue Partie“ stand bei „Online gegen echte Spieler“ noch „Bald verfügbar – kommt in einer späteren Version“, obwohl Online längst da ist. Mit Online-Verbindung öffnet die Karte jetzt die Lobby; ohne Server steht dort ehrlich „Offline“.
- Neuer Test dafür.

## Alpha 0.49.0 – 12.12.2026 (Design: Ergebnisse)
- Lektion abgeschlossen: goldene Medaille und 1 bis 3 Sterne je nach Ergebnis (ab 60 % zwei, ab 90 % drei Sterne).
- Zeit-Challenge vorbei: Ergebnis-Fenster im Royal-Stil, bei neuem Rekord mit goldenem Pokal.
- Medaille (MedalIcon) und Royal-Fenster (royalAlert) als gemeinsame Bauteile für alle Ergebnis-Anzeigen.

## Alpha 0.48.0 – 12.12.2026 (Design: Online-Partie-Ende)
- Online-Partie beendet: Ergebnis-Karte unter dem Brett mit Pokal/Fahne/Handschlag und der Wertungsänderung als grüne bzw. rote Plakette.
- Ergebnis-Fenster im Royal-Stil (Krone, Goldrand, zentriert).

## Alpha 0.47.0 – 12.12.2026 (Design: Spielende und Akademie)
- Spielende-Fenster: großes Symbol (goldener Pokal bei Sieg, Fahne bei Niederlage, Handschlag bei Remis), Anzahl der Züge und die Wertungsänderung als grüne bzw. rote Plakette.
- Schachakademie: neuer Kopf mit Fortschrittsring, erledigten Lektionen, Anzahl Kurse und Zertifikaten.

## Alpha 0.46.0 – 12.12.2026 (Design: Erste Schritte)
- Startseite für neue Spieler: Karte „Erste Schritte“ mit drei Punkten – Regeln lernen (Schachakademie), erste Partie gegen den Computer, Tagesrätsel. Erledigte Punkte bekommen einen goldenen Haken; nach der ersten Partie verschwindet die Karte.

## Alpha 0.45.0 – 12.12.2026 (Design: Bibliothek)
- Klassische Partien: Jahreszahl als goldene Medaille vor jeder Partie.
- Mein Repertoire: freundliche Karte mit Erklärung, solange noch keine Zugfolge gespeichert ist.
- Abschluss-Prüfung des Design-Blocks: Klick-Rundgang über 727 Seiten (Deutsch/Englisch, dunkel/hell, Handy/Breitbild) ohne Fehler; 253 Tests grün.

## Alpha 0.44.0 – 12.12.2026 (Design: Kurse und Karriere)
- Kurs-Seite: neuer Kopf mit Fortschrittsring, erledigten Lektionen, bester Prüfung und Zertifikat.
- Karriere: Spielerbild (Monogramm in Gold) neben dem Namen; gesperrte Turniere eingeklappt unter „Noch gesperrt: 7 Turniere“ – die spielbaren stehen oben.
- Fortschrittsring als gemeinsames Bauteil (Lernen und Kurse).

## Alpha 0.43.0 – 12.12.2026 (Design: Begrüßung und Online-Listen)
- Startseite: Wer noch keine Partie gespielt hat, wird mit „Willkommen bei ChessVerse!“ begrüßt und bekommt einen Hinweis auf die erste Partie oder die Schachakademie (statt „Willkommen zurück!“).
- Online spielen: laufende Partien zeigen das Bild des Gegners.
- Live zuschauen: beide Spielerbilder überlappend neben jeder Partie.

## Alpha 0.42.0 – 12.12.2026 (Design: helles Design)
- Helles Design geprüft (Start, Profil, Wettkampf, Trainer, Partien).
- Ausgewählte Auswahl-Knöpfe (z. B. Trainer, Rätsel-Rangliste, Zeitkontrolle) jetzt in hellem Gold mit gut lesbarer Schrift – vorher im hellen Design dunkle Schrift auf Braun.

## Alpha 0.41.0 – 12.12.2026 (Design: Rätsel und Analyse)
- Rätsel lösen: auf großen Bildschirmen großes Brett links, rechts Rätselname, Wertung, Hinweis und Knöpfe.
- Partieanalyse: auf großen Bildschirmen Brett mit Navigation links, rechts Genauigkeit, Bewertungskurve, Erklärung zum Zug und Zugliste – ohne Scrollen sichtbar.
- Handy-Ansicht unverändert.
- Bildschirmfoto-Werkzeug schließt Tabs wieder (vorher lief der Speicher voll).

## Alpha 0.40.0 – 12.12.2026 (Design: Partie-Bildschirme)
- Online-Partie: Spielerbild, Landesflagge und Wertung in der Spielerleiste; Zugliste unter dem Brett (scrollt automatisch mit).
- Großer Bildschirm (ab ca. 860 Pixel Breite): Brett links, rechts eine Seitenleiste mit Zugtabelle (Nr. · Weiß · Schwarz), Status und Knöpfen – für Online-Partien, Zuschauen und Partien gegen den Computer oder zu zweit.
- Zugliste als eigenes Bauteil (MoveStrip, MoveTable), von beiden Partie-Seiten genutzt.
- 2 neue Tests (Breitbild-Zugtabelle offline und online).

## Alpha 0.39.0 – 12.12.2026 (Design-Feinschliff)
- Profil: neue Karte „Bilanz“ mit Siegen, Remis und Niederlagen pro Spielart und farbigem Balken (vorher drei schmale Karten mit abgeschnittenen Wörtern). Auf großen Bildschirmen zweispaltig mit den letzten 6 Partien.
- Lernen: Fortschrittsring auf dem Handy klein neben der Überschrift, Kennzahlen in einer Reihe.
- Karriere: Einstieg mit Symbolen statt Emojis, Titel-Weg als goldene Zeitleiste.
- Wettkampfzentrum: neuer Kopf mit deiner Turnierbilanz (Turniere, Siege, bester Platz) und großem Start-Knopf.
- Persönlicher Trainer: Kopf mit Trainer-Bild, Tagesfortschritt und deinem Spielstil.
- Erfolge: Abzeichen mit Goldmedaille, wenn erreicht; auf großen Bildschirmen in drei Spalten.
- Klick-Rundgang: 727 Seiten ohne Fehler.

## Alpha 0.38.1 – 12.12.2026 (Fehlerjagd)
- Klick-Rundgang über 710 Seiten (Deutsch und Englisch, Handy- und Breitbild) mit neuen Testdaten für Statistik, Rätsel-Rangliste, Profil und Turnier: keine Fehler.
- Online-Bereich: Dein Symbol steht jetzt neben deinem Namen (vorher auf dem Handy unten unter den Knöpfen).
- Rätsel-Rangliste: Filter in zwei klaren Reihen (Wertung/Zeit-Challenge und Alle/Freunde).
- Turnier: alle Paarungszeilen gleich hoch.

## Alpha 0.38.0 – 12.12.2026 (Turnier unter Freunden)
- **Turniere unter Freunden** (neue Kachel im Online-Bereich): Turnier mit 3 bis 8 Plätzen und fester Bedenkzeit anlegen. Deine Freunde sehen es und treten bei. Du startest, sobald mindestens 3 dabei sind.
- **Jeder gegen jeden**: Beim Start stehen alle Paarungen fest, Farben möglichst ausgeglichen. Jede Partie spielt ihr, wann ihr beide Zeit habt: einer tippt „Spielen“ (der andere bekommt eine Einladung), der andere „Annehmen“.
- Tabelle (Sieg 2, Remis 1), Fortschrittsbalken, alle Paarungen mit Ergebnis, Sieger mit Pokal.
- Wird eine Turnierpartie ohne Zug abgebrochen, ist die Paarung wieder frei. Der Gründer kann eine Paarung kampflos werten (z. B. wenn jemand nicht erscheint) oder das Turnier absagen.
- Neue Datenbank-Datei `supabase/015_friend_tournament.sql` (einmal im SQL-Editor ausführen, nach 014).

## Alpha 0.37.0 – 12.12.2026 (Spielerprofil)
- **Profil bearbeiten** (Online-Bereich, statt „Name ändern“): Name, kurzer Text „Über mich“ (bis 140 Zeichen, Schimpfwörter werden ersetzt), Symbol (Anfangsbuchstabe oder eine Schachfigur), Farbe, Land mit Flagge und Lieblingseröffnung aus der Bibliothek.
- Symbol und Flagge erscheinen in Ranglisten, Freundeslisten und im Spielerprofil; dort stehen auch „Über mich“ und die Lieblingseröffnung.
- Neue Datenbank-Datei `supabase/014_profile_more.sql` (einmal im SQL-Editor ausführen, nach 013).

## Alpha 0.36.0 – 12.12.2026 (Rätsel-Rangliste)
- **Rätsel-Rangliste** (im Online-Bereich und in der Rätsel-Übersicht, wenn du online bist): Rätsel-Wertung oder Rekord der Zeit-Challenge, weltweit oder nur mit Freunden. Platz 1–3 mit Medaille, dein Platz wird angezeigt.
- Deine Werte werden automatisch gemeldet (beim Öffnen der Rangliste und alle 30 Sekunden im Hintergrund, nur wenn sich etwas geändert hat).
- Fehler behoben: Beim Neuladen einiger Online-Seiten (Spielerprofil, Statistik) kam intern eine Fehlermeldung „setState returned a Future“.
- Neue Datenbank-Datei `supabase/013_puzzle_ranking.sql` (einmal im SQL-Editor ausführen, nach 012).

## Alpha 0.35.0 – 12.12.2026 (Zug bestätigen, Zug vormerken)
- **Zug bestätigen**: Der Zug wird erst nach „Senden“ abgeschickt, mit „Zurück“ kann man ihn noch ändern. Einstellbar unter Einstellungen → Online-Partien: Nie, Nur Fernschach (Standard) oder Immer.
- **Zug vormerken**: Während der Gegner nachdenkt, eigene Figur und Zielfeld antippen. Das Feld wird rötlich markiert und der Zug sofort gespielt, wenn man am Zug ist (falls er dann erlaubt ist). Erneut antippen löscht ihn. Umwandlung beim Vormerken immer in eine Dame. Im Fernschach aus. Abschaltbar in den Einstellungen.
- Keine neue Datenbank-Datei nötig.

## Alpha 0.34.0 – 12.12.2026 (Online-Statistik)
- **Meine Statistik** (neue Kachel im Online-Bereich, auch unter Profil → Statistiken → Online): Wertungsverlauf als Kurve, Bilanz gesamt, beste und aktuelle Siegesserie, stärkster besiegter Gegner.
- Bilanz **nach Farbe** (Weiß/Schwarz) und **nach Bedenkzeit** (Bullet, Blitz, Schnellschach, Fernschach).
- Bilanz **gegen jeden einzelnen Gegner**; Antippen öffnet sein Profil.
- Im Spielerprofil: „Deine Bilanz gegen …“ und die Wertungsänderung (+/−) bei jeder Partie.
- Neue Datenbank-Datei `supabase/012_rating_history.sql` (einmal im SQL-Editor ausführen, nach 011). Ältere Partien haben noch keinen Wertungswert, sie zählen trotzdem in der Bilanz.

## Alpha 0.33.0 – 12.12.2026 (Kurznachrichten)
- **Kurznachrichten in der Online-Partie**: Über das Sprechblasen-Symbol einen festen Satz schicken (Viel Glück!, Gut gespielt!, Schöner Zug!, Ups!, Danke!, Bis bald!). Er erscheint 4 Sekunden als Blase neben dem Namen. Kein freier Text, also kein Ärger.
- Höchstens eine Nachricht alle 3 Sekunden; nach dem Ende noch 10 Minuten möglich („Gut gespielt!“).
- Schalter „Nachrichten des Gegners ausblenden“.
- Fehler behoben: Arena-Liste kam vom Server in umgekehrter Reihenfolge (jetzt die nächste zuerst).
- Neue Datenbank-Datei `supabase/011_game_emotes.sql` (einmal im SQL-Editor ausführen, nach 010).

## Alpha 0.32.0 – 12.12.2026 (Wochen-Rangliste, Online-Abzeichen)
- **Wochen-Rangliste**: In der Weltrangliste zwischen „Gesamt“ (Wertung) und „Diese Woche“ umschalten. Diese Woche zählt ab Montag: Sieg 2 Punkte, Remis 1. Jede Woche startet alles neu.
- **Online-Abzeichen** (neue Gruppe „Online“ unter Erfolge): Weltbürger (erste Online-Partie), Erster Online-Sieg, Weltklasse (10 Siege), Stammspieler (25 Partien), Fernschachspieler (eine Fernpartie beendet).
- Neue Datenbank-Datei `supabase/010_weekly.sql` (einmal im SQL-Editor ausführen, nach 009).

## Alpha 0.31.0 – 12.12.2026 (Verlauf nachholen)
- Online- und Fernpartien landen jetzt **immer** im Verlauf – auch wenn die Partie endete, während die Seite zu war (z. B. Gegner gibt in einer Fernpartie auf oder die Zeit läuft ab).
- Die App holt fehlende Partien beim Start und immer dann nach, wenn eine eigene laufende Partie endet (höchstens die letzten 20). Jede Partie wird nur einmal eingetragen.

## Alpha 0.30.0 – 12.12.2026 (Clan-Verwaltung)
- **Rollen im Clan**: Anführer, Offizier, Mitglied – sichtbar in der Mitgliederliste.
- Über das Menü (⋮) neben einem Mitglied: zum Offizier ernennen / zurückstufen, Anführer übergeben (nur Anführer), aus dem Clan entfernen (Anführer; Offiziere nur einfache Mitglieder). Mit Sicherheitsfrage.
- **Clan bearbeiten** (Anführer): Motto, Farbe, offen/geschlossen.
- Verlässt der Anführer den Clan, übernimmt der Offizier mit dem frühesten Beitritt (sonst das älteste Mitglied); ist niemand mehr da, wird der Clan aufgelöst.
- Offiziere können jetzt auch Clan-Duelle starten und annehmen und sehen den Hinweis dazu.
- Neue Datenbank-Datei `supabase/009_clan_admin.sql` (einmal im SQL-Editor ausführen, nach 008).

## Alpha 0.29.0 – 12.12.2026 (Hinweise)
- **Rote Zähler** zeigen, wo etwas auf dich wartet: Partien, in denen du am Zug bist, Einladungen, Freundschaftsanfragen und Clan-Duell-Herausforderungen (für den Anführer).
- Zu sehen auf „Spielen“ unten in der Navigation, auf der Kachel „Online spielen“ und im Online-Bereich bei „Online spielen“, „Freunde“ und „Clans“. Im Browser-Tab steht dann z. B. „(3) ChessVerse“.
- Die App fragt alle 30 Sekunden nach. Wer schon einmal online war, bekommt die Hinweise gleich beim Start.

## Alpha 0.28.0 – 12.12.2026 (Clan-Duelle)
- **Clan-Duelle**: Im Clan unter „Clan-Duelle“ fordern Anführer einen anderen Clan heraus (Bedenkzeit 1+0 bis 5+0, Dauer 20–60 Minuten). Der andere Clan hat 24 Stunden zum Annehmen oder Ablehnen.
- Während des Duells bekommt jedes Mitglied automatisch Gegner aus dem anderen Clan (wie in der Arena). Clan-Punkte = Summe der Arena-Punkte der Mitglieder; große Anzeige „LAEU 11 : 5 TURM“ und Sieger am Ende.
- Clan-Duelle zählen nicht mehr als eigene Arenen (Limit 2 offene Arenen pro Person).
- Neue Datenbank-Datei `supabase/008_clan_duel.sql` (einmal im SQL-Editor ausführen, nach 007).

## Alpha 0.27.0 – 12.12.2026 (Fernschach)
- **Fernschach**: Partien mit 1, 3 oder 7 Tagen Bedenkzeit pro Zug. Nach jedem Zug steht die Uhr wieder auf voll. Die Seite darf geschlossen werden; laufende Partien stehen unter „Online spielen“.
- Uhr zeigt bei langen Zeiten Tage und Stunden (z. B. „2 T 16 Std“) und rechnet ab dem letzten Zug laut Server.
- „Deine laufenden Partien“ zeigt jetzt, wo **du am Zug** bist.
- Offene Herausforderungen: verwaiste normale Herausforderungen (älter als 10 Minuten) werden ausgeblendet, Fern-Herausforderungen bleiben 3 Tage sichtbar.
- Server prüft die Bedenkzeit (1–60 Minuten oder 1, 2, 3, 5, 7 Tage).
- Neue Datenbank-Datei `supabase/007_daily.sql` (einmal im SQL-Editor ausführen, nach 006).

## Alpha 0.26.1 – 12.12.2026 (Fehlerbehebung)
- Spielerprofil zeigt jetzt immer die aktuelle Wertung und Partienzahl (vorher konnte ein alter Stand aus der Liste stehen bleiben).
- „Live zuschauen“ blendet verlassene Partien aus (Uhr seit über zwei Minuten abgelaufen, niemand hat den Zeitsieg geholt).
- Großer Klick-Rundgang auf Deutsch und Englisch (hell und dunkel, Handy- und PC-Größe): rund 900 Seiten, keine Fehler, keine abgeschnittenen Texte.

## Alpha 0.26.0 – 12.12.2026 (Zuschauen und Spielerprofile)
- **Live zuschauen**: laufende Partien deiner Freunde ansehen (Brett, Uhren und Züge in Echtzeit, nur ansehen).
- **Spielerprofile**: In der Weltrangliste und in der Freundesliste auf einen Namen tippen zeigt Wertung, Partienzahl und die letzten 20 Partien. Jede Partie lässt sich analysieren.
- Server-Regel: Zuschauen dürfen nur Freunde eines Spielers.
- Neue Datenbank-Datei `supabase/006_watch.sql` (einmal im SQL-Editor ausführen, nach 005).

## Alpha 0.25.0 – 12.12.2026 (Arena-Turniere)
- Neu im Online-Bereich: **Arena-Turniere** mit echten Spielern. Jeder kann eine Arena erstellen (Bedenkzeit 1+0 bis 10+0, Dauer 10–60 Minuten, Start sofort oder später).
- Mitspielen: Nach jeder Partie kommt automatisch der nächste freie Gegner (möglichst nicht derselbe wie eben). „Pause“ stoppt die Suche.
- Punkte: Sieg 2, Remis 1; nach zwei Siegen in Folge zählt alles doppelt (Flammen-Symbol). Live-Tabelle und Endstand mit Pokalen.
- Arena-Partien zählen auch für die Online-Wertung und landen im Verlauf.
- Neue Datenbank-Datei `supabase/005_arena.sql` (einmal im SQL-Editor ausführen, nach 004).

## Alpha 0.24.0 – 12.12.2026 (Remis, Revanche, Verlauf)
- Online-Partie: „Remis anbieten“. Der Gegner sieht einen Hinweis mit Annehmen/Ablehnen. Das Angebot verfällt mit dem nächsten Zug.
- Nach der Partie: „Revanche“ fordert denselben Gegner mit getauschten Farben heraus.
- Beendete Online-Partien landen im eigenen Partieverlauf (mit Gegnername) und lassen sich wie jede Partie analysieren. Im Profil gibt es eine Online-Statistik.
- Neue Datenbank-Datei `supabase/004_draw_offer.sql` (einmal im SQL-Editor ausführen, nach 003).

## Alpha 0.23.0 – 12.12.2026 (Zugprüfung auf dem Server)
- Online-Partien sind jetzt schummelsicher: Der Server prüft jeden Zug selbst nach den Schachregeln (Rochade, en passant, Umwandlung, Schach) und erkennt Matt und Patt selbst. Ein verändertes Programm kann weder ungültige Züge spielen noch sich einen Sieg eintragen. Andere Remis-Arten (Wiederholung, 50 Züge, zu wenig Material) nimmt der Server nur als Remis an.
- Geprüft gegen die Regeln der App: 5.783 Stellungen und 400 Zufallspartien liefern auf dem Server genau dieselben erlaubten Züge, Stellungen und Ergebnisse.
- Neue Datenbank-Datei `supabase/003_move_check.sql` (einmal im SQL-Editor ausführen, nach 002).
- Test-Server der App verhält sich genauso.

## Alpha 0.22.0 – 12.12.2026 (Mehr Inhalte)
- Rätsel: viele neue, selbst erzeugte Rätsel. Jedes Rätsel wird automatisch nach Motiv sortiert (Gabel, Fesselung, Spieß, Abzugsangriff, Doppelschach, Grundreihenmatt, ersticktes Matt). Im Rätsel-Bereich gibt es dafür eigene Knöpfe.
- Akademie: drei neue Kurse – „Sicher spielen“ (Anfänger: hängende Figuren, angegriffene Figur retten, drei Antworten auf Schach), „Mehr Taktik“ (Abzugsangriff, Doppelschach, ersticktes Matt) und „Endspiel-Technik 2“ (Treppenmatt, Umwandlung, König vor dem Bauern). Jetzt 9 Kurse mit 27 Lektionen; alle Lösungen mit der Engine geprüft.
- Wiederholen-Vorschläge der Akademie mischen jetzt alle schwachen Themen.
- Bibliothek: Levitsky–Marshall 1912 (Goldmünzen-Partie) und Byrne–Fischer 1956 (Partie des Jahrhunderts), vier neue Begriffe.
- Eigenes App-Symbol (goldener König) für Browser, installierte Web-App und Android; Web-App-Manifest ergänzt; Android darf ins Internet (für Online).
- Wettkampfzentrum: Online-Kachel zeigt nicht mehr „Bald online“, wenn Online eingerichtet ist.
- Klick-Rundgang jetzt auch über alle Online-Seiten (mit Testdaten): ca. 380 Seiten je Sprache, Handy- und PC-Größe, keine Fehler.

## Alpha 0.21.0 – 12.12.2026 (Chat und Schnellsuche)
- Chat mit Freunden und Clan-Chat: Nachrichten bis 300 Zeichen, kommen in Echtzeit, Wortfilter (Schimpfwörter werden zu Sternchen), Melden-Fahne. Nur bestätigte Freunde bzw. Clan-Mitglieder können schreiben und lesen (Server-Regel).
- Spam-Bremse auf dem Server: höchstens 20 Nachrichten pro Minute.
- Lobby: „Gegner suchen“ nimmt die offene Herausforderung mit gleicher Bedenkzeit und der ähnlichsten Wertung; sonst wartest du selbst.
- Neue Datenbank-Datei `supabase/002_chat_matchmaking.sql` (einmal im SQL-Editor ausführen).

## Alpha 0.20.0 – 12.12.2026 (Online)
- Verbindung zum eigenen Supabase-Server (Free-Plan, EU). Anmeldung als Gast, ohne E-Mail. Ohne `online.json` bleibt die App komplett offline.
- Online-Bereich: Profil mit Online-Wertung (Start 1200) und Freundescode, Name ändern.
- Online spielen: Herausforderung erstellen (3+2, 5+3, 10+0, 15+10, Farbe wählbar), offene Herausforderungen annehmen, laufende Partien fortsetzen. Uhr läuft auf dem Server, Züge kommen in Echtzeit (plus Abfrage alle 2 s als Sicherheit). Aufgeben, Zeitüberschreitung, Matt/Patt/Remis. Wertung (Elo) rechnet der Server.
- Freunde: per Freundescode hinzufügen, Anfragen annehmen/ablehnen, Freunde herausfordern.
- Clans: gründen (Entwurf wird übernommen), suchen, beitreten, Mitglieder, verlassen.
- Weltrangliste (Top 100).
- Datenbank: `supabase/001_online.sql` mit Zeilen-Schutz (RLS). Wertung kann man nicht selbst ändern.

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
