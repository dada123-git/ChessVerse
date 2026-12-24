import '../storage/rating.dart';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../coach/coach_service.dart';
import '../coach/coaches.dart';
import '../coach/coach_elo.dart';

import '../online/online_game_page.dart' show OnlineLobbyPage;
import '../online/online_service.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gold_button.dart';
import '../../core/widgets/luxury_card.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/chess_clock.dart';
import '../board/chess_position.dart';
import '../board/game_page.dart';
import '../engine/chess_engine.dart';
import '../engine/level_badge.dart';
import '../../core/l10n/strings.dart';
import '../settings/settings_service.dart';

/// Gegen wen gespielt wird.
enum Opponent { computer, coach, local }

enum _ColorChoice { white, random, black }

/// Neue Partie einrichten – klar in Schritten:
/// 1. Gegner, 2. (nur Computer) Stärke und Farbe, 3. Zeit, dazu dezent
/// die Variante. Unten stehen eine Zusammenfassung und der Start-Button.
/// Alle Optionen bleiben erhalten; seltene liegen hinter „Mehr …“.
class GameSetupPage extends StatefulWidget {
  const GameSetupPage({
    super.key,
    this.opponent = Opponent.computer,
    this.chess960 = false,
    this.antichess = false,
  });

  /// Räuberschach vorauswählen (z. B. aus „Schachvarianten“).
  final bool antichess;

  /// Vorauswahl des Gegners.
  final Opponent opponent;

  /// Chess960 vorauswählen (z. B. aus „Schachvarianten“).
  final bool chess960;

  @override
  State<GameSetupPage> createState() => _GameSetupPageState();
}

class _GameSetupPageState extends State<GameSetupPage> {
  late Opponent _opponent = widget.opponent;
  int _level = 3;
  Persona _coach = CoachService.instance.persona;
  late int _coachElo = _startElo(_coach);

  /// Startstärke eines Coaches: zuletzt gewählt, sonst seine eigene Elo,
  /// immer auf eine wählbare Stufe gerundet (z. B. Henrik 2350 -> 2000).
  static int _startElo(Persona p) =>
      coachEloFor(CoachService.instance.lastElo[p.name] ?? p.profile.elo).elo;
  _ColorChoice _color = _ColorChoice.white;
  ThinkTime _thinkTime = ThinkTime.normal;
  late bool _chess960 = widget.chess960 && !widget.antichess;
  late bool _antichess = widget.antichess;

  /// null = ohne Uhr
  TimeControl? _timeControl;
  bool _custom = false;
  bool _showMoreTimes = false;
  bool _showAdvanced = false;
  int _customMinutes = 10;
  int _customIncrement = 5;

  // Zu zweit am Gerät (zuletzt benutzte Werte aus den Einstellungen).
  late final _whiteName = TextEditingController(
      text: SettingsService.instance.value.localWhiteName);
  late final _blackName = TextEditingController(
      text: SettingsService.instance.value.localBlackName);
  late bool _tableMode = SettingsService.instance.value.localTableMode;
  late bool _pieceFlip =
      SettingsService.instance.value.localPieceFlip && !_tableMode;
  late bool _autoRotate = SettingsService.instance.value.localAutoRotate &&
      !_tableMode &&
      !_pieceFlip;
  late bool _allowUndo = SettingsService.instance.value.localAllowUndo;

  @override
  void dispose() {
    _whiteName.dispose();
    _blackName.dispose();
    super.dispose();
  }

  /// Die beliebtesten Zeiten als große Kacheln.
  static const _mainTimes = [
    TimeControl(180, 2),
    TimeControl(600, 0),
    TimeControl(1800, 0),
  ];

  static const _minuteSteps = [1, 2, 3, 5, 10, 15, 20, 30, 45, 60, 90, 120];
  static const _incrementSteps = [0, 1, 2, 3, 5, 10, 15, 20, 30, 60];

  bool get _vsComputer => _opponent != Opponent.local;
  bool get _isCoach => _opponent == Opponent.coach;
  EngineLevel get _engineLevel => EngineLevel.all[_level - 1];

  TimeControl? get _effectiveTc => _custom
      ? TimeControl(_customMinutes * 60, _customIncrement)
      : _timeControl;

  void _start() {
    final PieceColor human = switch (_color) {
      _ColorChoice.white => PieceColor.white,
      _ColorChoice.black => PieceColor.black,
      _ColorChoice.random =>
        Random().nextBool() ? PieceColor.white : PieceColor.black,
    };
    final white = _whiteName.text.trim();
    final black = _blackName.text.trim();
    if (!_vsComputer) {
      // Für das nächste Mal merken.
      SettingsService.instance.update((x) => x.copyWith(
            localWhiteName: white,
            localBlackName: black,
            localAutoRotate: _autoRotate,
            localTableMode: _tableMode,
            localPieceFlip: _pieceFlip,
            localAllowUndo: _allowUndo,
          ));
    }
    if (_isCoach) CoachService.instance.rememberElo(_coach, _coachElo);
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => GamePage(
        computerLevel: _isCoach ? coachEngineLevel(_coachElo) : _vsComputer ? _engineLevel : null,
        humanColor: human,
        thinkTime: _thinkTime,
        timeControl: _effectiveTc,
        chess960: _chess960,
        antichess: _antichess,
        whiteName: _vsComputer || white.isEmpty ? null : white,
        blackName: _vsComputer || black.isEmpty ? null : black,
        autoRotate: !_vsComputer && _autoRotate,
        tableMode: !_vsComputer && _tableMode,
        pieceFlip: !_vsComputer && _pieceFlip,
        allowUndo: _vsComputer || _allowUndo,
        // Gegen Computer und Coach gibt es keine Elo (wie bei großen
        // Schachseiten): nur Online-Partien zählen.
        rated: !_vsComputer,
        coach: _isCoach ? _coach : null,
        coachElo: _isCoach ? _coachElo : null,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    var step = 1;
    return RoyalScaffold(
      appBar: AppBar(
        title: Text(tx('Neue Partie', 'New game'), style: AppText.display(22)),
        centerTitle: true,
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _StepTitle(step++, tx('Gegen wen spielst du?', 'Who do you play against?')),
                ..._opponentStep(),
                if (_vsComputer && !_isCoach) ...[
                  const SizedBox(height: 26),
                  _StepTitle(step++, tx('Wie stark ist der Computer?', 'How strong is the computer?')),
                  _LevelPicker(
                    level: _engineLevel,
                    onChanged: (n) => setState(() => _level = n),
                  ),
                ],
                if (_isCoach) ...[
                  const SizedBox(height: 26),
                  _StepTitle(step++, tx('Wähle deinen Coach', 'Choose your coach')),
                  SizedBox(
                    height: 104,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final p in Persona.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: InkWell(
                              key: Key('setup_coach_${p.name}'),
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => setState(() {
                                _coach = p;
                                _coachElo = _startElo(p);
                              }),
                              child: Container(
                                width: 88,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: _coach == p ? AppColors.gold : AppColors.divider,
                                      width: _coach == p ? 2 : 1),
                                ),
                                child: Column(children: [
                                  CoachAvatar(p, size: 48),
                                  const SizedBox(height: 3),
                                  Text(p.label.split(' ').last,
                                      maxLines: 1, overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                                  Text(p.profile.specialty.label,
                                      maxLines: 1, overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                                ]),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${_coach.label}: ${_coach.profile.playStyle}. ${_coach.profile.speech}.',
                      key: const Key('setup_coach_info'),
                      style: TextStyle(color: AppColors.gold, fontSize: 12.5),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SmallLabel(tx('Spielstärke des Coaches', 'Coach strength')),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final e in kCoachElos)
                        ChoiceChip(
                          key: Key('coach_elo_${e.elo}'),
                          selected: _coachElo == e.elo,
                          label: Text('${e.elo} · ${e.label}', style: const TextStyle(fontSize: 12)),
                          onSelected: (_) => setState(() => _coachElo = e.elo),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tx('${_coach.label.split(' ').last} behält Persönlichkeit und Stil, spielt aber so stark wie gewählt. Die Erklärungen passen sich an.',
                        '${_coach.label.split(' ').last} keeps personality and style but plays at the chosen strength. Explanations adapt.'),
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                  ),
                ],
                if (_vsComputer) ...[
                  const SizedBox(height: 14),
                  _SmallLabel(tx('Deine Farbe', 'Your colour')),
                  const SizedBox(height: 8),
                  _ColorPicker(
                    value: _color,
                    onChanged: (c) => setState(() => _color = c),
                  ),
                ],
                if (!_vsComputer) ...[
                  const SizedBox(height: 26),
                  _StepTitle(step++, tx('Wer spielt?', 'Who is playing?')),
                  _NameField(
                    fieldKey: const Key('local_white_name'),
                    controller: _whiteName,
                    white: true,
                    hint: tx('Weiß', 'White'),
                  ),
                  const SizedBox(height: 8),
                  _NameField(
                    fieldKey: const Key('local_black_name'),
                    controller: _blackName,
                    white: false,
                    hint: tx('Schwarz', 'Black'),
                  ),
                  const SizedBox(height: 10),
                  _OptionSwitch(
                    switchKey: const Key('local_auto_rotate'),
                    icon: Icons.screen_rotation_alt,
                    title: tx('Brett automatisch drehen', 'Rotate board automatically'),
                    subtitle: tx('Nach jedem Zug sitzt die Seite am Zug unten.',
                        'After each move the side to move sits at the bottom.'),
                    value: _autoRotate,
                    onChanged: (v) => setState(() {
                      _autoRotate = v;
                      if (v) {
                        _tableMode = false;
                        _pieceFlip = false;
                      }
                    }),
                  ),
                  const SizedBox(height: 8),
                  _OptionSwitch(
                    switchKey: const Key('local_table_mode'),
                    icon: Icons.table_restaurant,
                    title: tx('Tischmodus', 'Table mode'),
                    subtitle: tx(
                        'Handy liegt zwischen euch. Nach jedem Zug dreht sich das ganze Brett um 180° zu dem, der dran ist.',
                        'Phone lies between you. After each move the whole board turns 180° to whoever is to move.'),
                    value: _tableMode,
                    onChanged: (v) => setState(() {
                      _tableMode = v;
                      if (v) {
                        _autoRotate = false;
                        _pieceFlip = false;
                      }
                    }),
                  ),
                  const SizedBox(height: 8),
                  _OptionSwitch(
                    switchKey: const Key('local_piece_flip'),
                    icon: Icons.flip,
                    title: tx('Figuren drehen (Brett bleibt)', 'Flip pieces (board stays)'),
                    subtitle: tx(
                        'Handy liegt zwischen euch. Das Brett bleibt liegen, aber alle Figuren drehen sich zu dem, der dran ist.',
                        'Phone lies between you. The board stays, but all pieces turn to whoever is to move.'),
                    value: _pieceFlip,
                    onChanged: (v) => setState(() {
                      _pieceFlip = v;
                      if (v) {
                        _autoRotate = false;
                        _tableMode = false;
                      }
                    }),
                  ),
                  const SizedBox(height: 8),
                  _OptionSwitch(
                    switchKey: const Key('local_allow_undo'),
                    icon: Icons.undo,
                    title: tx('Zurücknehmen erlauben', 'Allow take-backs'),
                    subtitle: tx('Züge dürfen zurückgenommen werden.',
                        'Moves may be taken back.'),
                    value: _allowUndo,
                    onChanged: (v) => setState(() => _allowUndo = v),
                  ),
                ],
                if (_vsComputer) ...[
                  const SizedBox(height: 14),
                  Row(
                    key: const Key('computer_no_elo'),
                    children: [
                      Icon(Icons.info_outline, size: 18, color: AppColors.textMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _isCoach
                              ? tx('Trainingspartie: Hinweise, Erklärungen und Zug korrigieren. Gegen Coaches gibt es keine Elo.',
                                  'Training game: hints, explanations and move correction. Coach games do not count for Elo.')
                              : tx('Gegen den Computer gibt es keine Elo. Elo zählt nur bei Online-Partien. Zurücknehmen ist erlaubt.',
                                  'Computer games do not count for Elo. Only online games do. Take-backs are allowed.'),
                          style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 26),
                _StepTitle(step++, tx('Wie viel Zeit?', 'How much time?')),
                ..._timeStep(),
                const SizedBox(height: 18),
                _VariantSwitch(
                  switchKey: const Key('variant_960'),
                  icon: Icons.shuffle,
                  title: 'Chess960',
                  subtitle: tx('Variante mit zufälliger Grundreihe', 'Variant with a random back rank'),
                  value: _chess960,
                  onChanged: (v) => setState(() {
                    _chess960 = v;
                    if (v) _antichess = false;
                  }),
                ),
                const SizedBox(height: 8),
                _VariantSwitch(
                  switchKey: const Key('variant_antichess'),
                  icon: Icons.local_fire_department_outlined,
                  title: tx('Räuberschach', 'Antichess'),
                  subtitle: _isCoach
                      ? tx('Schlagen ist Pflicht, wer alles los ist, gewinnt. Mit Coach nicht möglich: Einschalten wechselt zum Computer.',
                          'Capturing is compulsory, lose all your pieces to win. Not with a coach: switching on picks the computer.')
                      : tx('Schlagen ist Pflicht, wer zuerst alle Figuren los ist, gewinnt.',
                          'Capturing is compulsory, the first to lose all pieces wins.'),
                  value: _antichess,
                  onChanged: (v) => setState(() {
                    _antichess = v;
                    if (v) {
                      _chess960 = false;
                      // Der Coach kennt nur normales Schach.
                      if (_isCoach) _opponent = Opponent.computer;
                    }
                  }),
                ),
                if (_vsComputer) ...[
                  const SizedBox(height: 8),
                  _ExpandRow(
                    key: const Key('more_settings'),
                    label: tx('Weitere Einstellungen', 'More settings'),
                    open: _showAdvanced,
                    onTap: () =>
                        setState(() => _showAdvanced = !_showAdvanced),
                  ),
                  if (_showAdvanced) ...[
                    const SizedBox(height: 8),
                    _SmallLabel(tx('Rechenzeit des Computers pro Zug', 'Computer thinking time per move')),
                    const SizedBox(height: 4),
                    Text(
                        tx(
                            'Mehr Rechenzeit macht ihn ab Stufe 5 spürbar stärker. '
                                'Mit Schachuhr richtet er sich zusätzlich nach der Uhr.',
                            'More thinking time makes it noticeably stronger from '
                                'level 5. With a clock it also follows the clock.'),
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 13)),
                    const SizedBox(height: 8),
                    _Segmented<ThinkTime>(
                      values: ThinkTime.values,
                      selected: _thinkTime,
                      label: (t) => t.label,
                      keyOf: (t) => Key('think_${t.name}'),
                      onChanged: (t) => setState(() => _thinkTime = t),
                    ),
                  ],
                ],
              ],
            ),
          ),
          _SummaryBar(
            summary: _summary(),
            onStart: _start,
          ),
        ],
      ),
    );
  }

  String _summary() {
    final tc = _effectiveTc;
    final parts = <String>[
      _isCoach
          ? tx('Gegen ${_coach.label} ($_coachElo Elo)', 'Against ${_coach.label} ($_coachElo Elo)')
          : _vsComputer
          ? tx('Gegen den Computer (Stufe $_level · ${_engineLevel.name})',
              'Against the computer (level $_level · ${_engineLevel.name})')
          : tx('Zu zweit an diesem Gerät', 'Two players on this device'),
      if (_vsComputer)
        switch (_color) {
          _ColorChoice.white => tx('Du spielst Weiß', 'You play White'),
          _ColorChoice.black => tx('Du spielst Schwarz', 'You play Black'),
          _ColorChoice.random => tx('Farbe per Zufall', 'Random colour'),
        },
      tc == null ? tx('Ohne Uhr', 'No clock') : tc.longLabel,
      if (_chess960) 'Chess960',
      if (_antichess) tx('Räuberschach', 'Antichess'),
    ];
    return parts.join(' · ');
  }

  List<Widget> _opponentStep() => [
        _OpponentCard(
          key: const Key('opp_computer'),
          icon: Icons.smart_toy_outlined,
          title: tx('Computer', 'Computer'),
          subtitle: tx('Klassische Partie ohne Coach, 9 Stufen mit Elo', 'Classic game without coach, 9 levels with Elo'),
          selected: _opponent == Opponent.computer,
          onTap: () => setState(() => _opponent = Opponent.computer),
        ),
        const SizedBox(height: 10),
        _OpponentCard(
          key: const Key('opp_coach'),
          icon: Icons.school_outlined,
          title: tx('Coach', 'Coach'),
          subtitle: tx('Trainingspartie mit Erklärungen, Hinweisen und Zugkorrektur',
              'Training game with explanations, hints and move correction'),
          selected: _opponent == Opponent.coach,
          onTap: () => setState(() {
            _opponent = Opponent.coach;
            _antichess = false; // Coaches spielen nur normales Schach.
          }),
        ),
        const SizedBox(height: 10),
        _OpponentCard(
          key: const Key('opp_local'),
          icon: Icons.people_outline,
          title: tx('Freund am selben Gerät', 'Friend on the same device'),
          subtitle: tx('Ihr spielt abwechselnd auf diesem Bildschirm', 'Take turns on this screen'),
          selected: _opponent == Opponent.local,
          onTap: () => setState(() => _opponent = Opponent.local),
        ),
        const SizedBox(height: 10),
        if (OnlineService.instance.configured)
          _OpponentCard(
            key: const Key('opp_online'),
            icon: Icons.public,
            title: tx('Online gegen echte Spieler', 'Online against real players'),
            subtitle: tx('Öffnet die Lobby: Gegner suchen, herausfordern, Fernschach',
                'Opens the lobby: find opponents, challenge, daily chess'),
            selected: false,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const OnlineLobbyPage()),
            ),
          )
        else
          _OpponentCard(
            key: const Key('opp_online'),
            icon: Icons.public,
            title: tx('Online gegen echte Spieler', 'Online against real players'),
            subtitle: tx('In dieser Version ist kein Online-Server eingerichtet',
                'No online server is set up in this build'),
            selected: false,
            badge: tx('Offline', 'Offline'),
            onTap: null,
          ),
      ];

  List<Widget> _timeStep() {
    Widget tile(TimeControl? tc) {
      final selected = !_custom && _timeControl == tc;
      return _TimeTile(
        key: Key(tc == null ? 'tc_none' : 'tc_${tc.label}'),
        big: tc?.label,
        small: tc == null ? tx('Ohne Uhr', 'No clock') : tc.category.label,
        selected: selected,
        onTap: () => setState(() {
          _custom = false;
          _timeControl = tc;
        }),
      );
    }

    final moreTimes =
        TimeControl.presets.where((t) => !_mainTimes.contains(t)).toList();
    final selectedIsHidden = _custom ||
        (_timeControl != null && !_mainTimes.contains(_timeControl));

    return [
      LayoutBuilder(builder: (context, c) {
        final perRow = c.maxWidth < 420 ? 2 : 4;
        final w = (c.maxWidth - 10 * (perRow - 1)) / perRow;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final tc in [null, ..._mainTimes])
              SizedBox(width: w, child: tile(tc)),
          ],
        );
      }),
      const SizedBox(height: 10),
      _ExpandRow(
        key: const Key('more_times'),
        label: selectedIsHidden
            ? tx('Mehr Zeitkontrollen (gewählt: ${_effectiveTc!.label})',
                'More time controls (selected: ${_effectiveTc!.label})')
            : tx('Mehr Zeitkontrollen', 'More time controls'),
        open: _showMoreTimes,
        onTap: () => setState(() => _showMoreTimes = !_showMoreTimes),
      ),
      if (_showMoreTimes) ...[
        const SizedBox(height: 10),
        for (final cat in ClockCategory.values)
          if (moreTimes.any((t) => t.category == cat)) ...[
            _SmallLabel(cat.label),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tc in moreTimes.where((t) => t.category == cat))
                  _Chip(
                    key: Key('tc_${tc.label}'),
                    label: tc.label,
                    selected: !_custom && _timeControl == tc,
                    onTap: () => setState(() {
                      _custom = false;
                      _timeControl = tc;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        _SmallLabel(tx('Eigene Zeit', 'Custom time')),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: _Chip(
            key: const Key('tc_custom'),
            label: tx('Eigene Zeit einstellen', 'Set custom time'),
            selected: _custom,
            onTap: () => setState(() => _custom = true),
          ),
        ),
        if (_custom) ...[
          const SizedBox(height: 10),
          _Stepper(
            key: const Key('custom_minutes'),
            label: tx('Minuten pro Spieler', 'Minutes per player'),
            value: '$_customMinutes',
            onMinus: () => setState(() =>
                _customMinutes = _step(_minuteSteps, _customMinutes, -1)),
            onPlus: () => setState(() =>
                _customMinutes = _step(_minuteSteps, _customMinutes, 1)),
          ),
          const SizedBox(height: 8),
          _Stepper(
            key: const Key('custom_increment'),
            label: tx('Sekunden Gutschrift pro Zug', 'Seconds added per move'),
            value: '$_customIncrement',
            onMinus: () => setState(() => _customIncrement =
                _step(_incrementSteps, _customIncrement, -1)),
            onPlus: () => setState(() => _customIncrement =
                _step(_incrementSteps, _customIncrement, 1)),
          ),
          const SizedBox(height: 6),
          Text(tx('Ergibt: ${_effectiveTc!.longLabel}', 'Result: ${_effectiveTc!.longLabel}'),
              style: TextStyle(color: AppColors.gold, fontSize: 13)),
        ],
      ],
    ];
  }

  static int _step(List<int> steps, int value, int dir) {
    final i = steps.indexOf(value);
    return steps[(i + dir).clamp(0, steps.length - 1)];
  }
}

// -----------------------------------------------------------------------------
// Bausteine
// -----------------------------------------------------------------------------

class _StepTitle extends StatelessWidget {
  const _StepTitle(this.number, this.title);

  final int number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.goldGradient,
            ),
            child: Text('$number',
                style: TextStyle(
                    color: AppColors.onGold,
                    fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: AppText.display(21))),
        ],
      ),
    );
  }
}

class _SmallLabel extends StatelessWidget {
  const _SmallLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: AppText.overline());
}

LinearGradient _selectedBackground() => LinearGradient(colors: [
      AppColors.gold.withValues(alpha: 0.24),
      AppColors.surfaceLow,
    ]);

class _OpponentCard extends StatelessWidget {
  const _OpponentCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: LuxuryCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        background: selected ? _selectedBackground() : null,
        child: Row(
          children: [
            Icon(icon, color: AppColors.gold, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: AppColors.text,
                          fontSize: 17,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: TextStyle(
                          color: AppColors.textMuted, fontSize: 13)),
                ],
              ),
            ),
            if (badge != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.6)),
                ),
                child: Text(badge!,
                    style: TextStyle(
                        color: AppColors.gold,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              )
            else
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColors.gold : AppColors.textMuted,
              ),
          ],
        ),
      ),
    );
  }
}

/// Stufe 1–9 als Leiste zum Antippen, mit Name und Beschreibung.
class _LevelPicker extends StatelessWidget {
  const _LevelPicker({required this.level, required this.onChanged});

  final EngineLevel level;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final n = level.number;
    final max = EngineLevel.all.length;
    return LuxuryCard(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 14),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('level_minus'),
                onPressed: n > 1 ? () => onChanged(n - 1) : null,
                icon: const Icon(Icons.remove_circle_outline),
                color: AppColors.gold,
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(tx('STUFE $n von $max', 'LEVEL $n of $max'),
                        style: AppText.overline(),
                        key: const Key('level_number')),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(level.name,
                          textAlign: TextAlign.center,
                          style: AppText.display(22)),
                    ),
                    const SizedBox(height: 2),
                    if (level.persona.isNotEmpty)
                      Text(level.persona,
                          key: const Key('level_persona'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: AppColors.gold, fontSize: 13.5, fontStyle: FontStyle.italic)),
                    const SizedBox(height: 2),
                    Text(level.description,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 13)),
                    const SizedBox(height: 4),
                    Row(
                      key: const Key('level_elo'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        levelBadge(n, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          tx('ca. ${kComputerRating[n]} Elo', 'approx. ${kComputerRating[n]} Elo'),
                          style: TextStyle(color: AppColors.gold, fontSize: 12.5, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('level_plus'),
                onPressed: n < max ? () => onChanged(n + 1) : null,
                icon: const Icon(Icons.add_circle_outline),
                color: AppColors.gold,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                for (var i = 1; i <= max; i++)
                  Expanded(
                    child: GestureDetector(
                      key: Key('level_$i'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 2, vertical: 8),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: i == n ? 12 : 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            gradient: i <= n ? AppColors.goldGradient : null,
                            color: i <= n ? null : AppColors.divider,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(tx('leicht', 'easy'),
                    style:
                        TextStyle(color: AppColors.textMuted, fontSize: 11)),
                Text(tx('sehr stark', 'very strong'),
                    style:
                        TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.value, required this.onChanged});

  final _ColorChoice value;
  final ValueChanged<_ColorChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    return _Segmented<_ColorChoice>(
      values: _ColorChoice.values,
      selected: value,
      keyOf: (c) => Key('color_${c.name}'),
      label: (c) => switch (c) {
        _ColorChoice.white => tx('Weiß', 'White'),
        _ColorChoice.random => tx('Zufall', 'Random'),
        _ColorChoice.black => tx('Schwarz', 'Black'),
      },
      leading: (c) => switch (c) {
        _ColorChoice.white => const _Dot(Color(0xFFFBF7EE)),
        _ColorChoice.black => const _Dot(Color(0xFF1B1A1F)),
        _ColorChoice.random =>
          Icon(Icons.shuffle, size: 16, color: AppColors.gold),
      },
      onChanged: onChanged,
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(color: AppColors.gold, width: 1.5),
        ),
      );
}

/// Schlichter Umschalter mit mehreren Feldern (Segmente).
class _Segmented<T> extends StatelessWidget {
  const _Segmented({
    required this.values,
    required this.selected,
    required this.label,
    required this.keyOf,
    required this.onChanged,
    this.leading,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final Key Function(T) keyOf;
  final Widget Function(T)? leading;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          for (final v in values)
            Expanded(
              child: GestureDetector(
                key: keyOf(v),
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(v),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: v == selected ? AppColors.goldGradient : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (leading != null) ...[
                        leading!(v),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          label(v),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: v == selected
                                ? AppColors.onGold
                                : AppColors.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    super.key,
    this.big,
    required this.small,
    required this.selected,
    required this.onTap,
  });

  /// null = Unendlich-Symbol (ohne Uhr)
  final String? big;
  final String small;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16),
      background: selected ? _selectedBackground() : null,
      child: Column(
        children: [
          SizedBox(
            height: 32,
            child: big == null
                ? Icon(Icons.all_inclusive,
                    size: 30,
                    color: selected ? AppColors.gold : AppColors.text)
                : Text(big!,
                    style: AppText.display(26,
                        color: selected ? AppColors.gold : AppColors.text)),
          ),
          const SizedBox(height: 4),
          Text(small,
              style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.gold : AppColors.surfaceHigh,
      shape: StadiumBorder(
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(label,
              style: TextStyle(
                  color: selected ? AppColors.onGold : AppColors.text,
                  fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

class _ExpandRow extends StatelessWidget {
  const _ExpandRow({
    super.key,
    required this.label,
    required this.open,
    required this.onTap,
  });

  final String label;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Icon(open ? Icons.expand_less : Icons.expand_more,
                color: AppColors.gold),
            const SizedBox(width: 6),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      color: AppColors.gold, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Eingabe eines Spielernamens (leer = „Weiß“/„Schwarz“).
class _NameField extends StatelessWidget {
  const _NameField({
    required this.fieldKey,
    required this.controller,
    required this.white,
    required this.hint,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final bool white;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      maxLength: 20,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        counterText: '',
        labelText: white
            ? tx('Name für Weiß', 'Name for White')
            : tx('Name für Schwarz', 'Name for Black'),
        hintText: hint,
        prefixIcon: Padding(
          padding: const EdgeInsets.all(14),
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: white ? const Color(0xFFFBF7EE) : const Color(0xFF1B1A1F),
              border: Border.all(color: AppColors.gold, width: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}

/// Schalter mit Symbol, Titel und kurzer Erklärung.
class _OptionSwitch extends StatelessWidget {
  const _OptionSwitch({
    required this.switchKey,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final Key switchKey;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.gold, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: AppColors.text, fontWeight: FontWeight.w700)),
                Text(subtitle,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Switch(
            key: switchKey,
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.onGold,
            activeTrackColor: AppColors.gold,
          ),
        ],
      ),
    );
  }
}

class _VariantSwitch extends StatelessWidget {
  const _VariantSwitch({
    required this.switchKey,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final Key switchKey;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.gold, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: AppColors.text, fontWeight: FontWeight.w700)),
                Text(subtitle,
                    style:
                        TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Switch(
            key: switchKey,
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.onGold,
            activeTrackColor: AppColors.gold,
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    super.key,
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final String value;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return LuxuryCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(
                    color: AppColors.text, fontWeight: FontWeight.w600)),
          ),
          IconButton(
            key: const Key('minus'),
            onPressed: onMinus,
            icon: Icon(Icons.remove_circle_outline,
                color: AppColors.gold),
          ),
          SizedBox(
            width: 40,
            child: Text(value,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: AppColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w800)),
          ),
          IconButton(
            key: const Key('plus'),
            onPressed: onPlus,
            icon:
                Icon(Icons.add_circle_outline, color: AppColors.gold),
          ),
        ],
      ),
    );
  }
}

/// Feste Leiste unten: Zusammenfassung und großer Start-Button.
class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.summary, required this.onStart});

  final String summary;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        border: Border(
            top: BorderSide(color: AppColors.gold.withValues(alpha: 0.3))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(summary,
              key: const Key('setup_summary'),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: AppColors.text, fontSize: 14, height: 1.35)),
          const SizedBox(height: 10),
          GoldButton(
            key: const Key('start_game'),
            label: tx('Partie starten', 'Start game'),
            icon: Icons.play_arrow_rounded,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}
