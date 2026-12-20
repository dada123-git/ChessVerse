# ChessRegent Online – Konzept (Stand 11.12.2026)

**Status (12.12.2026, Alpha 0.20.0):** Supabase-Projekt (Free, EU Irland) ist angelegt, Datenbank `supabase/001_online.sql` eingespielt, Gast-Anmeldung an. Online-Partien, Freunde, Clans und Rangliste sind eingebaut. Kosten: 0 €. Zugangsdaten nur in `online.json` (nicht im Repo).
In der App (ab Alpha 0.17.0) sind die Online-Teile als Oberfläche und Datenmodell vorbereitet und mit „Bald online“ markiert.

## 1. Was online kommen soll

| Funktion | Kurz erklärt |
|---|---|
| Online spielen | Echte Gegner mit ähnlicher Wertung, mit Schachuhr (Blitz, Schnellschach) |
| Clans / Vereine | Gruppe mit Name, Kürzel, Motto, Farbe; Clan-Rangliste, Clan-Turniere |
| Freunde | Per Freundescode hinzufügen, herausfordern |
| Chat | Nur unter Freunden und im Clan, Wortfilter, Melden-Knopf, Sperren |
| Globale Rangliste | Alle Spieler nach ChessRegent-Wertung |
| Sync | Profil, Partien, Rätsel- und Akademie-Fortschritt auf mehreren Geräten |

## 2. Technik-Vorschlag: Supabase (Free-Plan)

Supabase ist eine fertige Server-Plattform: Datenbank (PostgreSQL), Anmeldung (Auth), Echtzeit-Nachrichten (Realtime) und Server-Funktionen (Edge Functions).

Free-Plan laut supabase.com/pricing (abgerufen 11.12.2026, kann sich ändern):

- 0 $ im Monat, bis zu 2 aktive Projekte
- 500 MB Datenbank, 1 GB Dateispeicher, 5 GB Datenverkehr
- 50.000 aktive Nutzer pro Monat (Anmeldung)
- Realtime: 200 gleichzeitige Verbindungen, 2 Mio. Nachrichten pro Monat
- 500.000 Aufrufe von Edge Functions
- **Wichtig:** Free-Projekte werden nach 1 Woche ohne Nutzung pausiert (lassen sich wieder starten).
- Nächste Stufe: Pro ab 25 $ im Monat. Erst nötig, wenn viele Leute gleichzeitig spielen.

Für Tests mit Freunden und eine erste kleine Beta reicht der Free-Plan gut aus. Budget bleibt bei 0 €.

## 3. Datenmodell (passt zu `lib/features/online/online_models.dart`)

| Tabelle | Wichtigste Spalten |
|---|---|
| `profiles` | id (= Auth-ID), name, country, rating, clan_tag, created_at |
| `games` | id, white_id, black_id, time_control, moves (UCI), result, started_at, ended_at |
| `clans` | id, name, tag (eindeutig), motto, color, open, owner_id |
| `clan_members` | clan_id, player_id, role (leader/officer/member) |
| `friendships` | player_a, player_b, status (pending/accepted/blocked) |
| `messages` | id, from_id, to_id oder clan_id, text (max. 300 Zeichen), sent_at, reported |
| `ratings_history` | player_id, rating, date |

Sicherheit: **Row Level Security** (Zeilen-Schutz) auf jeder Tabelle. Beispiel: Eine Nachricht sieht nur, wer Absender, Empfänger oder Clan-Mitglied ist. Züge prüft der Server (Edge Function mit derselben Regel-Logik), damit niemand schummelt.

## 4. Ablauf einer Online-Partie

1. Spieler tippt „Online spielen“ → Eintrag in eine Warteschlange (Edge Function `matchmaking`).
2. Zwei Spieler mit ähnlicher Wertung (±150, später breiter) werden gepaart → Zeile in `games`.
3. Beide abonnieren den Realtime-Kanal `game:<id>`. Jeder Zug geht an die Edge Function `move`, die ihn prüft, speichert und weiterleitet.
4. Uhr läuft auf dem Server (Zeitstempel), die App zeigt sie nur an.
5. Ende → Wertung beider Spieler neu berechnen (Elo), Partie bleibt im Verlauf.

## 5. Schutz und Datenschutz

- Keine Zugangsdaten im Code: Server-Adresse und öffentlicher Schlüssel später per `--dart-define`, der geheime Service-Schlüssel **nie** in die App.
- DSGVO: Datenschutzerklärung, Konto löschen per Knopf, Daten in einer EU-Region (z. B. Frankfurt) anlegen.
- Kinder- und Jugendschutz: Chat standardmäßig nur mit bestätigten Freunden, Wortfilter, Melden, Sperren.
- Fair Play: Server prüft Züge; auffällige Genauigkeit über viele Partien markieren (später).
- Kein Pay-to-win: Online-Wertung nur durch Spielen.

## 6. Nächste Schritte (je ein Mini-Schritt, erst wenn du willst)

1. Du entscheidest, ob ChessRegent online gehen soll (Website-Hosting zuerst, z. B. Cloudflare Pages Free).
2. **Du** legst selbst ein kostenloses Supabase-Konto an (eigene E-Mail, Passwort nur bei dir).
3. Neues Projekt in Region EU (Frankfurt) anlegen.
4. Tabellen aus Abschnitt 3 anlegen (SQL-Datei liefere ich).
5. Anmeldung per E-Mail-Link einbauen (Paket `supabase_flutter`, Lizenz MIT – vor Einbau prüfen).
6. Profil-Sync und globale Rangliste (nur lesen) als erster Online-Teil.
7. Freunde, dann Clans, dann Online-Partien, Chat zuletzt.
8. Kleine Beta mit Freunden, danach Datenschutzerklärung und Veröffentlichung.

Bis dahin funktioniert alles weiter offline. Der Clan-Entwurf aus der App bleibt auf dem Gerät gespeichert und kann später hochgeladen werden.
