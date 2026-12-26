import '../l10n/strings.dart';

/// Fehlermeldungen von Server und Speicher sind intern deutsch. Für die
/// Anzeige stehen sie hier mit ihrem englischen Text; daraus schlägt [tx] die
/// übrigen Sprachen nach.
const errorTexts = {
  'Name: 1–24 Zeichen':
      'Name: 1–24 characters',
  'Name 3 bis 40 Zeichen':
      'Name: 3–40 characters',
  'Name: 3–40 Zeichen':
      'Name: 3–40 characters',
  'Text: höchstens 140 Zeichen':
      'Text: at most 140 characters',
  'Motto höchstens 80 Zeichen':
      'Motto: at most 80 characters',
  'Nachricht: 1–300 Zeichen':
      'Message: 1–300 characters',
  'Dieser Link gilt nicht mehr. Bitte einen neuen anfordern.':
      'This link is no longer valid. Please request a new one.',
  'Nicht angemeldet':
      'Not signed in',
  'nicht angemeldet':
      'Not signed in',
  'Du hast schon ein Konto.':
      'You already have an account.',
  'Diese E-Mail hat schon ein Konto. Bitte anmelden.':
      'This email already has an account. Please sign in.',
  'E-Mail oder Passwort falsch.':
      'Email or password is wrong.',
  'Bitte eine gültige E-Mail-Adresse eingeben':
      'Please enter a valid email address',
  'Passwort zu schwach: mindestens 8 Zeichen.':
      'Password too weak: at least 8 characters.',
  'Dieser Login-Name ist schon vergeben.':
      'This login name is already taken.',
  'Nur mit Konto möglich.':
      'Only possible with an account.',
  'Partie läuft nicht':
      'The game is not running',
  'Bitte kurz warten':
      'Please wait a moment',
  'Das bist du selbst':
      'That is you',
  'Anfrage gibt es schon':
      'There is already a request',
  'Du bist schon in einem Clan':
      'You are already in a clan',
  'Name oder Kürzel ist schon vergeben':
      'Name or tag is already taken',
  'Gibt es schon (Name oder Kürzel vergeben).':
      'Name or tag is already taken',
  'Clan nicht gefunden oder geschlossen':
      'Clan not found or closed',
  'Clan nicht gefunden':
      'Clan not found or closed',
  'Clan ist voll':
      'The clan is full',
  'Du bist in keinem Clan':
      'You are not in a clan',
  'Nur der Anführer':
      'Only the leader can do that.',
  'Nur der Anführer kann Rollen vergeben':
      'Only the leader can do that.',
  'Nur Anführer und Offiziere können Duelle starten':
      'Only leaders and officers can do that.',
  'Nur Anführer und Offiziere des herausgeforderten Clans':
      'Only leaders and officers can do that.',
  'Partie nicht gefunden':
      'Game not found',
  'Zu viele offene Herausforderungen':
      'Too many open challenges',
  'Partie nicht mehr offen':
      'This game is no longer open',
  'Nicht eingeladen':
      'You are not invited',
  'Du hast schon zwei offene Arenen':
      'You already have two open arenas',
  'Arena ist vorbei':
      'The arena is over',
  'Das Clan-Duell wurde noch nicht angenommen':
      'The clan duel has not been accepted yet',
  'Nur für Mitglieder der beiden Clans':
      'Only for members of the two clans',
  '3 bis 8 Plätze':
      '3 to 8 places',
  'Höchstens 3 laufende Turniere':
      'At most 3 running tournaments',
  'Turnier ist nicht mehr offen':
      'The tournament is no longer open',
  'Nur für Freunde des Gründers':
      'Only for friends of the founder',
  'Turnier ist voll':
      'The tournament is full',
  'Nur vor dem Start möglich':
      'Only possible before the start',
  'Der Gründer kann das Turnier nur absagen':
      'The founder can only cancel the tournament',
  'Nur der Gründer':
      'Only the founder can do that.',
  'Mindestens 3 Spieler':
      'At least 3 players',
  'Nicht gegen den eigenen Clan':
      'Not against your own clan',
  'Zwischen euren Clans läuft schon ein Duell':
      'There is already a duel between your clans',
  'Höchstens drei offene Herausforderungen':
      'At most three open challenges',
  'Herausforderung nicht mehr offen':
      'This challenge is no longer open',
  'Ungültiger Zug':
      'Invalid move',
  'Nicht am Zug':
      'It is not your turn',
  'Nur an Freunde':
      'Only to friends',
  'Zu viele Nachrichten, bitte kurz warten':
      'Too many messages, please wait a moment',
  'Nicht verbunden':
      'Not connected',
  'Online ist nicht eingerichtet.':
      'Online play is not set up.',
  'Nicht erlaubt (nur unter Freunden bzw. im eigenen Clan).':
      'Not allowed (only among friends or in your own clan).',
  'Nicht erlaubt':
      'You are not allowed to do that.',
  'Keine Berechtigung':
      'You are not allowed to do that.',
  'Nur der Besitzer.':
      'You are not allowed to do that.',
  'Nur der Besitzer darf Premium verschenken.':
      'You are not allowed to do that.',
  'Anmeldung abgelaufen. Bitte Seite neu laden.':
      'Your sign-in has expired. Please reload the page.',
  'Anmeldung fehlgeschlagen':
      'Sign-in failed',
  'Keine Verbindung zum Server':
      'No connection to the server. Are you connected to the internet?',
  'Keine Verbindung zum Server. Bist du mit dem Internet verbunden?':
      'No connection to the server. Are you connected to the internet?',
  'Bitte zuerst den Link in der Bestätigungs-Mail anklicken.':
      'Please click the link in the confirmation email first.',
  'Das ist schon dein Passwort. Du kannst dich damit anmelden.':
      'That is already your password. You can sign in with it.',
  'An diese Adresse können wir gerade keine Mail schicken. Bitte melde dich bei uns.':
      'We cannot send mail to this address at the moment. Please contact us.',
  'Zu viele Versuche. Bitte in ein paar Minuten nochmal.':
      'Too many attempts. Please try again in a few minutes.',
  'Gerade kommen zu viele Rückmeldungen. Bitte später nochmal.':
      'Too many attempts. Please try again in a few minutes.',
  'Wir haben dir eine Bestätigungs-Mail geschickt. Bitte den Link darin anklicken und danach hier nochmal „Konto erstellen“ tippen.':
      'We have sent you a confirmation email. Please click the link in it and then tap “Create account” here again.',
  'Bitte schreib etwas mehr.':
      'Please write a little more.',
  'Text zu lang (max. 2000 Zeichen).':
      'Text too long (max. 2000 characters).',
  'Kein gültiger Text (JSON).':
      'This is not a ChessRegent backup.',
  'Das ist keine ChessRegent-Sicherung.':
      'This is not a ChessRegent backup.',
  'Sicherung aus einer neueren App-Version.':
      'Backup from a newer app version.',
  'Die Sicherung ist leer.':
      'The backup is empty.',
};

/// Fehlermeldung [german] in der gewählten Sprache. Seltene technische
/// Meldungen werden außerhalb von Deutsch zu einem allgemeinen Satz.
String errorText(String german) {
  final en = errorTexts[german];
  if (en != null) return tx(german, en);
  if (!isEnglish) return german;
  const player = 'Spieler nicht gefunden: ';
  if (german.startsWith(player)) {
    final name = german.substring(player.length);
    return tx('Spieler nicht gefunden: $name', 'Player not found: $name');
  }
  const signIn = 'Anmeldung: ';
  if (german.startsWith(signIn)) {
    final detail = german.substring(signIn.length);
    return tx('Anmeldung: $detail', 'Sign-in: $detail');
  }
  if (german.startsWith('Eintrag ')) {
    return tx(german, 'The backup is damaged.');
  }
  return tx(german, 'That is not possible right now.');
}
