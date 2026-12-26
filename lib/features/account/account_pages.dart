/// Startbildschirm, Registrieren, Anmelden und die Wahl des Spielstands.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/app_info.dart';
import '../../core/l10n/strings.dart';
import '../../core/navigation/main_shell.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../online/online_api.dart';
import '../online/online_profile_widgets.dart';
import '../online/online_service.dart';
import '../settings/language_button.dart';
import '../storage/models.dart' show kAvatarColors;
import '../legal/legal_page.dart';
import 'account_service.dart';
import 'mail_link_stub.dart' if (dart.library.js_interop) 'mail_link_web.dart';

/// Entscheidet beim Start: Startbildschirm, Wahl des Spielstands oder App.
class StartGate extends StatelessWidget {
  const StartGate({super.key});

  @override
  Widget build(BuildContext context) {
    final account = AccountService.instance;
    final online = OnlineService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([account, online]),
      builder: (context, _) {
        if (!online.configured) return const MainShell();
        if (account.resettingPassword) return const NewPasswordPage();
        if (!account.welcomeDone) return const WelcomePage();
        if (account.needsChoice) return const CloudChoicePage();
        return const MainShell();
      },
    );
  }
}

String skillLabel(String s) => switch (s) {
      'beginner' => tx('Anfänger', 'Beginner'),
      'improver' => tx('Fortgeschritten', 'Intermediate'),
      _ => tx('Erfahren', 'Advanced'),
    };

/// Nach erfolgreicher Anmeldung/Registrierung: zurück zum Anfang.
Future<void> _finish(BuildContext context, {required bool newAccount}) async {
  final account = AccountService.instance;
  final cloud = await account.afterSignIn(newAccount: newAccount);
  await account.finishWelcome();
  if (!context.mounted) return;
  final nav = Navigator.of(context);
  nav.popUntil((r) => r.isFirst);
  // Muss gewählt werden, welcher Spielstand gilt, zeigt StartGate (die
  // Startseite unter allen anderen) jetzt die Wahl.
  if (cloud == null && account.restartNeeded) {
    await showDialog<void>(
      context: nav.context,
      builder: (context) => AlertDialog(
        title: Text(tx('Spielstand geladen', 'Progress loaded')),
        content: Text(tx('Bitte starte die App einmal neu, damit alles angezeigt wird.',
            'Please restart the app once so everything shows up.')),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }
}

/// Erster Bildschirm: Konto erstellen, Anmelden oder als Gast spielen.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      maxWidth: 460,
      child: Center(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          children: [
            const Center(child: LanguageButton(key: Key('welcome_language'))),
            const SizedBox(height: 26),
            const Center(child: BrandMark(size: 96)),
            const SizedBox(height: 18),
            Text(AppInfo.name, textAlign: TextAlign.center, style: AppText.display(34)),
            const SizedBox(height: 6),
            Text(
              tx('Spielen, lernen, besser werden.', 'Play, learn, improve.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 15),
            ),
            const SizedBox(height: 36),
            GoldButton(
              key: const Key('welcome_register'),
              label: tx('Konto erstellen', 'Create account'),
              icon: Icons.person_add_alt_1,
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const RegisterPage())),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('welcome_login'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              icon: const Icon(Icons.login),
              label: Text(tx('Anmelden', 'Sign in')),
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => const LoginPage())),
            ),
            const SizedBox(height: 22),
            TextButton(
              key: const Key('welcome_guest'),
              onPressed: () => AccountService.instance.finishWelcome(),
              child: Text(tx('Als Gast spielen', 'Play as guest')),
            ),
            Text(
              tx('Als Gast bleibt dein Spielstand nur auf diesem Gerät. Ein Konto kannst du jederzeit im Profil anlegen.',
                  'As a guest your progress stays on this device only. You can create an account any time in your profile.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 18),
            const LegalLinks(),
          ],
        ),
      ),
    );
  }
}

/// Fehlertext unter einem Formular.
Widget _errorBox(String? error) => error == null
    ? const SizedBox.shrink()
    : Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Text(
          error,
          key: const Key('account_error'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFFE57373), fontSize: 14, height: 1.4),
        ),
      );

String _plain(Object e) => e is OnlineException ? e.message : e.toString();

/// Registrieren: Login-Name, E-Mail, Passwort, Profilangaben.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  String _country = 'DE';
  int _color = 0;
  String? _skill;
  bool _age = false;
  bool _hide = true;
  bool _busy = false;
  String? _error;

  /// Ergebnis der Namensprüfung: null = noch nicht geprüft.
  bool? _nameFree;
  String _checkedName = '';

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _password2.dispose();
    super.dispose();
  }

  Future<void> _checkName() async {
    final n = _username.text.trim();
    if (usernameProblem(n) != null) return;
    final online = OnlineService.instance;
    try {
      await online.connect();
      if (!online.ready) return;
      final free = await online.api.usernameAvailable(n);
      if (mounted && _username.text.trim() == n) {
        setState(() {
          _nameFree = free;
          _checkedName = n;
        });
      }
    } catch (_) {
      // Prüfung ist nur eine Hilfe; beim Absenden wird nochmal geprüft.
    }
  }

  String? _problem() {
    final p = usernameProblem(_username.text) ??
        credentialsProblem(_email.text, _password.text);
    if (p != null) return p;
    if (_password.text != _password2.text) {
      return tx('Die beiden Passwörter sind nicht gleich.', 'The two passwords do not match.');
    }
    if (!_age) return tx('Bitte bestätige, dass du mindestens 13 Jahre alt bist.', 'Please confirm that you are at least 13.');
    return null;
  }

  Future<void> _submit() async {
    final problem = _problem();
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await OnlineService.instance.register(
        email: _email.text,
        password: _password.text,
        username: _username.text,
        country: _country,
        avatarColor: _color,
        skill: _skill,
      );
      if (!mounted) return;
      await _finish(context, newAccount: true);
    } catch (e) {
      if (mounted) setState(() => _error = _plain(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _username.text.trim();
    final nameProblem = name.isEmpty ? null : usernameProblem(name);
    final String? nameHint = nameProblem ??
        (_checkedName == name && _nameFree != null
            ? (_nameFree! ? tx('✓ Name ist frei', '✓ Name is available') : tx('Name ist schon vergeben', 'Name is taken'))
            : null);
    return RoyalScaffold(
      maxWidth: 520,
      appBar: AppBar(
        title: Text(tx('Konto erstellen', 'Create account'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            TextField(
              key: const Key('reg_username'),
              controller: _username,
              autofillHints: const [AutofillHints.newUsername],
              maxLength: 20,
              decoration: InputDecoration(
                labelText: tx('Login-Name', 'Username'),
                helperText: nameHint ?? tx('3–20 Zeichen: Buchstaben, Ziffern, Leerzeichen, _ . -', '3–20 characters: letters, digits, spaces, _ . -'),
                helperStyle: TextStyle(
                  color: nameHint == null
                      ? null
                      : (_nameFree == true && nameProblem == null ? const Color(0xFF81C784) : const Color(0xFFE57373)),
                ),
              ),
              onChanged: (_) => setState(() => _nameFree = null),
              onEditingComplete: _checkName,
              onTapOutside: (_) => _checkName(),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('reg_email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(labelText: tx('E-Mail', 'Email')),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('reg_password'),
              controller: _password,
              obscureText: _hide,
              autofillHints: const [AutofillHints.newPassword],
              decoration: InputDecoration(
                labelText: tx('Passwort (mind. 8 Zeichen)', 'Password (at least 8 characters)'),
                suffixIcon: IconButton(
                  tooltip: _hide ? tx('Zeigen', 'Show') : tx('Verbergen', 'Hide'),
                  icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _hide = !_hide),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('reg_password2'),
              controller: _password2,
              obscureText: _hide,
              decoration: InputDecoration(labelText: tx('Passwort wiederholen', 'Repeat password')),
            ),
            const SizedBox(height: 22),
            SectionHeader(tx('Land', 'Country')),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (c, _, _) in kOnlineCountries)
                  ChoiceChip(
                    key: Key('reg_country_$c'),
                    label: Text('${countryFlag(c)} ${countryName(c)}'),
                    selected: _country == c,
                    onSelected: (_) => setState(() => _country = c),
                  ),
                ChoiceChip(
                  key: const Key('reg_country_none'),
                  label: Text(tx('Keine Angabe', 'Not set')),
                  selected: _country.isEmpty,
                  onSelected: (_) => setState(() => _country = ''),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SectionHeader(tx('Spielstärke', 'Playing strength')),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in kSkills)
                  ChoiceChip(
                    key: Key('reg_skill_$s'),
                    label: Text(skillLabel(s)),
                    selected: _skill == s,
                    onSelected: (v) => setState(() => _skill = v ? s : null),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            SectionHeader(tx('Farbe', 'Colour')),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < kAvatarColors.length; i++)
                  GestureDetector(
                    key: Key('reg_color_$i'),
                    onTap: () => setState(() => _color = i),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: i == _color ? AppColors.gold : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: avatarCircle(
                        name: name.isEmpty ? '?' : name,
                        avatar: '',
                        colorIndex: i,
                        size: 40,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              key: const Key('reg_age'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _age,
              onChanged: (v) => setState(() => _age = v ?? false),
              title: Text(tx('Ich bin mindestens 13 Jahre alt.', 'I am at least 13 years old.')),
              subtitle: Text(
                tx('Deine E-Mail nutzen wir nur für die Anmeldung. Andere Spieler sehen nur deinen Login-Namen.',
                    'We only use your email to sign you in. Other players only see your username.'),
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('reg_privacy'),
                icon: Icon(Icons.privacy_tip_outlined, size: 18, color: AppColors.gold),
                label: Text(tx('Datenschutzerklärung lesen', 'Read privacy policy')),
                onPressed: () => openLegalPage(context, privacy: true),
              ),
            ),
            _errorBox(_error),
            const SizedBox(height: 18),
            _busy
                ? const Center(child: CircularProgressIndicator())
                : GoldButton(
                    key: const Key('reg_submit'),
                    label: tx('Konto erstellen', 'Create account'),
                    icon: Icons.check,
                    onPressed: _submit,
                  ),
            const SizedBox(height: 12),
            TextButton(
              key: const Key('reg_to_login'),
              onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(builder: (_) => const LoginPage())),
              child: Text(tx('Schon ein Konto? Anmelden', 'Already have an account? Sign in')),
            ),
          ],
        ),
      ),
    );
  }
}

/// Anmelden mit E-Mail und Passwort.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = tx('Bitte E-Mail und Passwort eingeben.', 'Please enter email and password.'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await OnlineService.instance.login(email: _email.text, password: _password.text);
      if (!mounted) return;
      await _finish(context, newAccount: false);
    } catch (e) {
      if (mounted) setState(() => _error = _plain(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      maxWidth: 460,
      appBar: AppBar(
        title: Text(tx('Anmelden', 'Sign in'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            TextField(
              key: const Key('login_email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(labelText: tx('E-Mail', 'Email')),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('login_password'),
              controller: _password,
              obscureText: _hide,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: tx('Passwort', 'Password'),
                suffixIcon: IconButton(
                  tooltip: _hide ? tx('Zeigen', 'Show') : tx('Verbergen', 'Hide'),
                  icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _hide = !_hide),
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const Key('login_forgot'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => ForgotPasswordPage(email: _email.text.trim()))),
                child: Text(tx('Passwort vergessen?', 'Forgot your password?')),
              ),
            ),
            _errorBox(_error),
            const SizedBox(height: 14),
            _busy
                ? const Center(child: CircularProgressIndicator())
                : GoldButton(
                    key: const Key('login_submit'),
                    label: tx('Anmelden', 'Sign in'),
                    icon: Icons.login,
                    onPressed: _submit,
                  ),
            const SizedBox(height: 12),
            TextButton(
              key: const Key('login_to_register'),
              onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(builder: (_) => const RegisterPage())),
              child: Text(tx('Noch kein Konto? Konto erstellen', 'No account yet? Create one')),
            ),
          ],
        ),
      ),
    );
  }
}

/// „Passwort vergessen“: E-Mail eingeben, Link kommt per Mail.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, this.email = ''});

  /// Schon beim Anmelden eingetippte Adresse.
  final String email;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final _email = TextEditingController(text: widget.email);
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    if (!looksLikeEmail(_email.text.trim())) {
      setState(() => _error = tx('Bitte eine gültige E-Mail-Adresse eingeben.', 'Please enter a valid email address.'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await OnlineService.instance.sendPasswordReset(_email.text, returnTo: mailReturnAddress);
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) setState(() => _error = _plain(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RoyalScaffold(
      maxWidth: 460,
      appBar: AppBar(
        title: Text(tx('Passwort vergessen', 'Forgot password'), style: AppText.display(20)),
        centerTitle: true,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: _sent
            ? [
                Icon(Icons.mark_email_read_outlined, size: 56, color: AppColors.gold),
                const SizedBox(height: 16),
                Text(tx('Schau in dein Postfach', 'Check your inbox'),
                    key: const Key('forgot_sent'),
                    textAlign: TextAlign.center,
                    style: AppText.display(24)),
                const SizedBox(height: 12),
                Text(
                  tx('Wenn es zu ${_email.text.trim()} ein Konto gibt, kommt gleich eine Mail. Tippe auf den Link darin und wähle ein neues Passwort.\n\nNichts da? Schau auch im Spam-Ordner nach.',
                      'If there is an account for ${_email.text.trim()}, an email is on its way. Tap the link in it and choose a new password.\n\nNothing there? Check your spam folder too.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, height: 1.5),
                ),
                const SizedBox(height: 26),
                GoldButton(
                  key: const Key('forgot_back'),
                  label: tx('Zurück zur Anmeldung', 'Back to sign in'),
                  icon: Icons.login,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 10),
                TextButton(
                  key: const Key('forgot_again'),
                  onPressed: () => setState(() => _sent = false),
                  child: Text(tx('Andere Adresse oder nochmal senden', 'Use another address or send again')),
                ),
              ]
            : [
                Text(
                  tx('Gib die E-Mail-Adresse deines Kontos ein. Wir schicken dir einen Link, mit dem du ein neues Passwort wählst.',
                      'Enter the email address of your account. We will send you a link to choose a new password.'),
                  style: TextStyle(color: AppColors.textMuted, height: 1.5),
                ),
                const SizedBox(height: 18),
                TextField(
                  key: const Key('forgot_email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(labelText: tx('E-Mail', 'Email')),
                ),
                _errorBox(_error),
                const SizedBox(height: 22),
                _busy
                    ? const Center(child: CircularProgressIndicator())
                    : GoldButton(
                        key: const Key('forgot_submit'),
                        label: tx('Link schicken', 'Send link'),
                        icon: Icons.mail_outline,
                        onPressed: _send,
                      ),
              ],
      ),
    );
  }
}

/// Aus der Mail geöffnet: neues Passwort wählen, danach gleich angemeldet.
class NewPasswordPage extends StatefulWidget {
  const NewPasswordPage({super.key});

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  bool _hide = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _password2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final account = AccountService.instance;
    final link = account.passwordLink;
    if (_busy || link == null) return;
    final problem = _password.text.length < 8
        ? tx('Das Passwort braucht mindestens 8 Zeichen.', 'The password needs at least 8 characters.')
        : _password.text != _password2.text
            ? tx('Die beiden Passwörter sind nicht gleich.', 'The two passwords do not match.')
            : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await OnlineService.instance.resetPassword(link: link, password: _password.text);
      if (!mounted) return;
      // War dieses Gerät schon mit dem Konto verbunden, bleibt sein
      // Spielstand; sonst wie bei jeder Anmeldung.
      if (account.needsChoice) {
        await _finish(context, newAccount: false);
      } else {
        await account.finishWelcome();
      }
      account.closePasswordReset();
    } on LinkExpiredException {
      account.expirePasswordLink();
    } catch (e) {
      if (mounted) setState(() => _error = _plain(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = AccountService.instance;
    final cancel = TextButton(
      key: const Key('newpw_cancel'),
      onPressed: _busy ? null : account.closePasswordReset,
      child: Text(tx('Abbrechen', 'Cancel')),
    );
    return RoyalScaffold(
      maxWidth: 460,
      child: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 48, 20, 32),
          children: account.passwordLinkExpired
              ? [
                  Icon(Icons.link_off, size: 56, color: AppColors.gold),
                  const SizedBox(height: 16),
                  Text(tx('Dieser Link gilt nicht mehr', 'This link is no longer valid'),
                      key: const Key('newpw_expired'),
                      textAlign: TextAlign.center,
                      style: AppText.display(24)),
                  const SizedBox(height: 12),
                  Text(
                    tx('Links aus unseren Mails sind nur kurz gültig und klappen nur einmal. Fordere einfach einen neuen an.',
                        'Links in our emails are valid for a short time and work only once. Just request a new one.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted, height: 1.5),
                  ),
                  const SizedBox(height: 26),
                  GoldButton(
                    key: const Key('newpw_request'),
                    label: tx('Neuen Link anfordern', 'Request a new link'),
                    icon: Icons.mail_outline,
                    onPressed: () => Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => const ForgotPasswordPage())),
                  ),
                  const SizedBox(height: 10),
                  cancel,
                ]
              : [
                  Text(tx('Neues Passwort', 'New password'), textAlign: TextAlign.center, style: AppText.display(28)),
                  const SizedBox(height: 22),
                  TextField(
                    key: const Key('newpw_password'),
                    controller: _password,
                    obscureText: _hide,
                    autofillHints: const [AutofillHints.newPassword],
                    decoration: InputDecoration(
                      labelText: tx('Neues Passwort (mind. 8 Zeichen)', 'New password (at least 8 characters)'),
                      suffixIcon: IconButton(
                        tooltip: _hide ? tx('Zeigen', 'Show') : tx('Verbergen', 'Hide'),
                        icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('newpw_password2'),
                    controller: _password2,
                    obscureText: _hide,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(labelText: tx('Passwort wiederholen', 'Repeat password')),
                  ),
                  _errorBox(_error),
                  const SizedBox(height: 22),
                  _busy
                      ? const Center(child: CircularProgressIndicator())
                      : GoldButton(
                          key: const Key('newpw_submit'),
                          label: tx('Speichern und anmelden', 'Save and sign in'),
                          icon: Icons.check,
                          onPressed: _submit,
                        ),
                  const SizedBox(height: 10),
                  cancel,
                ],
        ),
      ),
    );
  }
}

/// Nach dem Anmelden auf einem Gerät mit eigenem Spielstand: welcher gilt?
class CloudChoicePage extends StatefulWidget {
  const CloudChoicePage({super.key});

  @override
  State<CloudChoicePage> createState() => _CloudChoicePageState();
}

class _CloudChoicePageState extends State<CloudChoicePage> {
  late Future<CloudSave?> _cloud = AccountService.instance.fetchCloud();
  bool _busy = false;
  String? _error;

  String _when(DateTime? d) => d == null
      ? '–'
      : '${d.day}.${d.month}.${d.year}, ${d.hour}:${d.minute.toString().padLeft(2, '0')}';

  Future<void> _run(Future<void> Function() f) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
      if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) setState(() => _error = _plain(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = AccountService.instance;
    return RoyalScaffold(
      maxWidth: 520,
      child: FutureBuilder<CloudSave?>(
        future: _cloud,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            // Nicht so tun, als gäbe es im Konto nichts: sonst würde der
            // Spielstand dort überschrieben.
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tx('Dein Spielstand im Konto konnte nicht geladen werden. Bist du mit dem Internet verbunden?',
                          'Your account progress could not be loaded. Are you connected to the internet?'),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    GoldButton(
                      key: const Key('choice_retry'),
                      label: tx('Nochmal versuchen', 'Try again'),
                      icon: Icons.refresh,
                      onPressed: () => setState(() {
                        _cloud = account.fetchCloud()..ignore();
                      }),
                    ),
                  ],
                ),
              ),
            );
          }
          final cloud = snap.data;
          final games = account.deviceHasProgress;
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 32),
            children: [
              Text(tx('Welcher Spielstand soll gelten?', 'Which progress should be used?'),
                  textAlign: TextAlign.center, style: AppText.display(26)),
              const SizedBox(height: 12),
              Text(
                tx('In deinem Konto und auf diesem Gerät gibt es je einen Spielstand. Der andere wird ersetzt.',
                    'There is progress both in your account and on this device. The other one will be replaced.'),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, height: 1.4),
              ),
              const SizedBox(height: 28),
              if (cloud != null) ...[
                GoldButton(
                  key: const Key('choice_cloud'),
                  label: tx('Spielstand aus dem Konto laden', 'Load progress from account'),
                  icon: Icons.cloud_download_outlined,
                  onPressed: _busy
                      ? () {}
                      : () => _run(() async {
                            if (!await account.useCloud(cloud)) account.restartNeeded = true;
                          }),
                ),
                const SizedBox(height: 6),
                Text(
                  tx('Gespeichert am ${_when(cloud.updatedAt)}', 'Saved on ${_when(cloud.updatedAt)}'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 18),
              ],
              OutlinedButton.icon(
                key: const Key('choice_device'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                icon: const Icon(Icons.phone_android),
                label: Text(tx('Spielstand von diesem Gerät behalten', 'Keep progress from this device')),
                onPressed: _busy ? null : () => _run(account.keepDevice),
              ),
              if (games)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    tx('Er wird dann in dein Konto gespeichert.', 'It will then be saved to your account.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ),
              if (_busy) const Padding(padding: EdgeInsets.only(top: 20), child: Center(child: CircularProgressIndicator())),
              if (account.restartNeeded)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(tx('Bitte starte die App einmal neu.', 'Please restart the app once.'),
                      textAlign: TextAlign.center),
                ),
              _errorBox(_error),
            ],
          );
        },
      ),
    );
  }
}
