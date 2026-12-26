/// Impressum und Datenschutzerklärung (in der App lesbar).
///
/// Anschrift und Kontakt-E-Mail stehen NICHT im Quellcode. Sie kommen beim
/// Bauen aus der Datei `impressum.json` (nicht in Git):
///   flutter build web --release --dart-define-from-file=online.json
///       --dart-define-from-file=impressum.json
/// mit den Schlüsseln IMPRINT_ADDRESS (Zeilen mit \n trennen) und
/// IMPRINT_EMAIL.
///
/// © 2026 David Erdtmann. Alle Rechte vorbehalten.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/app_info.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/royal_scaffold.dart';

/// Anschrift für das Impressum (aus impressum.json, sonst leer).
const String imprintAddress = String.fromEnvironment('IMPRINT_ADDRESS');

/// Kontakt-E-Mail für Impressum und Datenschutz (aus impressum.json).
const String imprintEmail = String.fromEnvironment('IMPRINT_EMAIL');

/// Stand der Texte.
const String legalDate = '23.12.2026';

/// Öffnet die Seite. [privacy] springt nicht, zeigt aber den Datenschutz
/// zuerst (für den Link bei der Anmeldung).
void openLegalPage(BuildContext context, {bool privacy = false}) {
  Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => LegalPage(privacyFirst: privacy)));
}

/// Kleiner Link „Impressum · Datenschutz“ (Startbildschirm, Anmeldung).
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: AppColors.textMuted, fontSize: 12.5, decoration: TextDecoration.underline);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton(
          key: const Key('legal_imprint_link'),
          onPressed: () => openLegalPage(context),
          child: Text(tx('Impressum', 'Imprint'), style: style),
        ),
        Text('·', style: TextStyle(color: AppColors.textMuted)),
        TextButton(
          key: const Key('legal_privacy_link'),
          onPressed: () => openLegalPage(context, privacy: true),
          child: Text(tx('Datenschutz', 'Privacy'), style: style),
        ),
      ],
    );
  }
}

class LegalPage extends StatelessWidget {
  const LegalPage({super.key, this.privacyFirst = false});

  final bool privacyFirst;

  @override
  Widget build(BuildContext context) {
    final imprint = _imprint();
    final privacy = _privacy();
    return RoyalScaffold(
      decor: false,
      appBar: AppBar(title: Text(tx('Impressum & Datenschutz', 'Imprint & privacy'))),
      child: ListView(
        key: const Key('legal_page'),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          if (isEnglish)
            _p(tx(
                'Impressum und Datenschutz gibt es nur auf Deutsch.',
                'This imprint and privacy policy are written in German, the language of the provider. '
                    'In short: no ads, no tracking, data is only used to run the app. '
                    'Questions: use "Give feedback" in the app.')),
          ...(privacyFirst ? [...privacy, ...imprint] : [...imprint, ...privacy]),
        ],
      ),
    );
  }

  // ── Impressum ──────────────────────────────────────────────────────────
  List<Widget> _imprint() {
    final hasAddress = imprintAddress.trim().isNotEmpty;
    final hasEmail = imprintEmail.trim().isNotEmpty;
    return [
      _h1('Impressum', key: const Key('legal_imprint')),
      _p('Angaben gemäß § 5 DDG'),
      _p([
        AppInfo.author,
        if (hasAddress) imprintAddress.replaceAll(r'\n', '\n'),
      ].join('\n')),
      _p(hasEmail
          ? 'Kontakt: E-Mail $imprintEmail'
          : 'Kontakt: über „Rückmeldung geben“ in der App (Profil oder Startseite).'),
      if (!hasAddress)
        _note('ChessRegent ist eine kostenlose, private Testversion. '
            'Die vollständige Anschrift wird spätestens zum offiziellen Start ergänzt.'),
      _p('Verantwortlich für den Inhalt nach § 18 Abs. 2 MStV: ${AppInfo.author} (Anschrift wie oben).'),
      _p('Verbraucherstreitbeilegung: Ich bin nicht bereit und nicht verpflichtet, an '
          'Streitbeilegungsverfahren vor einer Verbraucherschlichtungsstelle teilzunehmen.'),
      _p('${AppInfo.name} – ${AppInfo.copyright}'),
      const SizedBox(height: 18),
    ];
  }

  // ── Datenschutz ────────────────────────────────────────────────────────
  List<Widget> _privacy() {
    final contact = imprintEmail.trim().isNotEmpty
        ? 'per E-Mail an $imprintEmail oder über „Rückmeldung geben“ in der App'
        : 'über „Rückmeldung geben“ in der App';
    return [
      _h1('Datenschutzerklärung', key: const Key('legal_privacy')),
      _p('Stand: $legalDate · gilt für die App ${AppInfo.name} (Web-Testversion).'),

      _h2('1. Verantwortlicher'),
      _p('${AppInfo.author} (Kontaktdaten siehe Impressum). Erreichbar $contact.'),

      _h2('2. Kurz gesagt'),
      _bullet('Du kannst ohne Konto als Gast spielen. Dann bleibt dein Spielstand nur auf deinem Gerät.'),
      _bullet('Keine Werbung, kein Tracking, keine Analyse-Dienste, keine Cookies zu Werbezwecken.'),
      _bullet('Wir verkaufen keine Daten und geben sie nur an die unten genannten Dienstleister, '
          'die wir zum Betrieb der App brauchen.'),
      _bullet('Im Shop wird in der Testversion kein echtes Geld verarbeitet.'),

      _h2('3. Aufruf der Web-App (Hosting bei Cloudflare)'),
      _p('Die Web-App wird über Cloudflare (Cloudflare, Inc., USA) ausgeliefert. Beim Aufruf '
          'verarbeitet Cloudflare technisch nötige Daten wie IP-Adresse, Zeitpunkt, aufgerufene Datei '
          'und Browser-Kennung, um die Seite auszuliefern und vor Angriffen zu schützen. '
          'Rechtsgrundlage: Art. 6 Abs. 1 lit. f DSGVO (sicherer, funktionierender Betrieb). '
          'Cloudflare ist unter dem EU-US Data Privacy Framework zertifiziert.'),

      _h2('4. Daten auf deinem Gerät'),
      _p('Die App speichert im Speicher deines Browsers (localStorage) bzw. deines Geräts: '
          'Profilname, Einstellungen, Partien, Analysen, Rätsel-, Akademie- und Karrierefortschritt, '
          'Notizen und Ähnliches, auf langsamen Geräten auch eine passende Bild-Auflösung. Das ist für die Funktion der App unbedingt nötig '
          '(§ 25 Abs. 2 TDDDG). Du löschst diese Daten über Einstellungen → Zurücksetzen oder '
          'indem du die Website-Daten im Browser löschst.'),

      _h2('5. Konto und Online-Funktionen (Supabase)'),
      _p('Für Konto, Cloud-Spielstand und Online-Funktionen nutzen wir Supabase '
          '(Supabase, Inc., USA) als Auftragsverarbeiter. Dabei werden verarbeitet:'),
      _bullet('Bei einem Konto: E-Mail-Adresse, Passwort (nur verschlüsselt gespeichert), '
          'Login-Name, Land, Spielstärke-Angabe, Avatar-Farbe, Bestätigung „mindestens 13 Jahre“.'),
      _bullet('E-Mails zur Bestätigung deiner Anmeldung und, wenn du „Passwort vergessen“ nutzt, zum Zurücksetzen deines Passworts.'),
      _bullet('Cloud-Spielstand: eine Sicherung deiner App-Daten (siehe Punkt 4), '
          'nur für dich lesbar – wenn du ihn wählst.'),
      _bullet('Online-Profil und Spieldaten: Anzeigename, Land, Avatar, „Über mich“, '
          'Wertungen und Verlauf, Online-Partien, Remis-Angebote, Emotes, Chat-Nachrichten, '
          'Freunde, Clans, Turniere und Ranglisten.'),
      _bullet('Technische Daten in Server-Protokollen (z. B. IP-Adresse, Zeitpunkt).'),
      _p('Für andere Spieler sichtbar sind dein Login-Name bzw. Anzeigename, Profilangaben, '
          'Wertungen, Ranglisten und Online-Partien. Deine E-Mail-Adresse sieht niemand.'),
      _p('Rechtsgrundlage: Art. 6 Abs. 1 lit. b DSGVO (die Funktionen, die du nutzt) und '
          'Art. 6 Abs. 1 lit. f DSGVO (Sicherheit, Missbrauchsschutz). Supabase kann Daten auch '
          'in den USA verarbeiten; Grundlage dafür sind die EU-Standardvertragsklauseln im '
          'Auftragsverarbeitungsvertrag mit Supabase.'),

      _h2('6. Rückmeldung geben'),
      _p('Wenn du „Rückmeldung geben“ nutzt, speichern wir deinen Text, die gewählte Art und '
          'Sterne, deinen Namen bzw. deine Konto-Kennung (falls angemeldet), die App-Version und '
          'einen kurzen Gerätehinweis (z. B. „web 390x844 de“), ebenfalls bei Supabase. '
          'Nur der Entwickler kann das lesen. Rechtsgrundlage: Art. 6 Abs. 1 lit. f DSGVO '
          '(Fehler finden, App verbessern).'),

      _h2('7. Sprachausgabe der Trainer'),
      _p('Die Trainerstimme nutzt die Sprachausgabe deines Browsers bzw. Geräts. Manche Stimmen '
          '(z. B. „Google“-Stimmen in Chrome) senden den vorgelesenen Text dafür an den Hersteller '
          'des Browsers. Wenn du das nicht willst, schalte in den Einstellungen die „Trainerstimme“ aus.'),

      _h2('8. Speicherdauer'),
      _bullet('Daten auf deinem Gerät: bis du sie löschst.'),
      _bullet('Konto und Online-Daten: bis du dein Konto löschst.'),
      _bullet('Rückmeldungen: bis sie bearbeitet sind, höchstens 2 Jahre.'),
      _bullet('Server-Protokolle: nur kurz, nach den Fristen von Cloudflare bzw. Supabase.'),

      _h2('9. Konto löschen'),
      _p('Du kannst dein Konto mit allen Online-Daten und dem Cloud-Spielstand selbst löschen: '
          'Einstellungen → Online-Konto → Online-Konto löschen. Oder schreib uns ($contact).'),

      _h2('10. Deine Rechte'),
      _p('Du hast das Recht auf Auskunft (Art. 15), Berichtigung (Art. 16), Löschung (Art. 17), '
          'Einschränkung (Art. 18), Datenübertragbarkeit (Art. 20) und Widerspruch (Art. 21 DSGVO). '
          'Melde dich dafür $contact. Du kannst dich außerdem bei einer '
          'Datenschutz-Aufsichtsbehörde beschweren, z. B. in deinem Bundesland.'),

      _h2('11. Alter'),
      _p('Ein Konto und die Online-Funktionen sind ab 13 Jahren erlaubt. Der Chat mit eigenen Texten öffnet '
          'sich erst, wenn du dein Alter (mindestens 13) und die Chat-Regeln bestätigt hast. Diese Bestätigung '
          'steht in deinen App-Einstellungen.'),

      _h2('12. Änderungen'),
      _p('Wenn sich die App ändert, passen wir diese Erklärung an. Es gilt die Fassung in der App.'),
    ];
  }

  // ── Bausteine ─────────────────────────────────────────────────────────
  static Widget _h1(String t, {Key? key}) => Padding(
        key: key,
        padding: const EdgeInsets.only(top: 8, bottom: 10),
        child: Text(t, style: AppText.display(26)),
      );

  static Widget _h2(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(t,
            style: TextStyle(color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.w700)),
      );

  static Widget _p(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: SelectableText(t, style: TextStyle(color: AppColors.text, fontSize: 14, height: 1.45)),
      );

  static Widget _bullet(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6, left: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('•  ', style: TextStyle(color: AppColors.gold, fontSize: 14, height: 1.45)),
            Expanded(
              child: SelectableText(t,
                  style: TextStyle(color: AppColors.text, fontSize: 14, height: 1.45)),
            ),
          ],
        ),
      );

  static Widget _note(String t) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
        ),
        child: Text(t, style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4)),
      );
}
