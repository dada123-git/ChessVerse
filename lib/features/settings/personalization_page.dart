import '../shop/shop_page.dart';
import '../shop/shop_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../board/chess_board.dart';
import '../board/chess_position.dart';
import '../premium/board_workshop_page.dart';
import '../premium/sound_packs_page.dart';
import '../board/game_show.dart';
import 'app_settings.dart';
import 'board_themes.dart';
import 'settings_service.dart';
import 'settings_widgets.dart';

/// Personalisierung: Hell/Dunkel, Brett, Figuren, Animationen.
/// Jede Änderung wird sofort gespeichert und in der Vorschau gezeigt.
class PersonalizationPage extends StatelessWidget {
  const PersonalizationPage({super.key});

  /// Beispielstellung für die Vorschau (Italienische Partie).
  static final _preview = ChessPosition.fromFen(
      'r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 3 3');

  @override
  Widget build(BuildContext context) {
    final service = SettingsService.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([service, ShopService.instance]),
      builder: (context, _) {
        final s = service.value;
        void set(AppSettings Function(AppSettings) f) => service.update(f);
        return RoyalScaffold(
          appBar: AppBar(),
          child: LayoutBuilder(builder: (context, box) => Column(children: [
            // Vorschau bleibt oben stehen, damit man jede Wahl sofort sieht.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: SizedBox(
                width: (box.maxHeight * 0.32).clamp(120.0, 300.0),
                child: _PreviewBoard(
                  position: _preview,
                  motion: s.pieceMotion,
                ),
              ),
            ),
            Expanded(child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
            children: [
              PageHeader(
                overline: tr.settingsOverline,
                title: tr.personalization,
                subtitle: tr.savedOnDevice,
              ),
              const SizedBox(height: 20),
              SettingsSection(
                title: tr.appearance,
                icon: Icons.contrast,
                children: [
                  ChoiceRow<AppThemeMode>(
                    title: tr.appearance,
                    keyPrefix: 'theme',
                    values: AppThemeMode.values,
                    selected: s.themeMode,
                    label: (m) => switch (m) {
                      AppThemeMode.dark => tr.themeDark,
                      AppThemeMode.light => tr.themeLight,
                      AppThemeMode.system => tr.themeSystem,
                    },
                    onSelected: (m) => set((x) => x.copyWith(themeMode: m)),
                  ),
                ],
              ),
              SettingsSection(
                title: tr.board,
                icon: Icons.grid_view,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 12, 6, 12),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 12,
                      children: [
                        for (final t in BoardTheme.all)
                          _BoardSwatch(
                            theme: t,
                            selected: t.id == s.boardTheme &&
                                ShopService.instance.owns(t.product),
                            locked: !ShopService.instance.owns(t.product),
                            onTap: () {
                              if (ShopService.instance.owns(t.product)) {
                                set((x) => x.copyWith(boardTheme: t.id));
                              } else {
                                Navigator.of(context).push(MaterialPageRoute<void>(
                                  builder: (_) => const ShopPage(),
                                ));
                              }
                            },
                          ),
                        _BoardSwatch(
                          theme: service.customBoard,
                          selected: s.boardTheme == BoardTheme.customId &&
                              ShopService.instance.premium,
                          locked: !ShopService.instance.premium,
                          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                              builder: (_) => const BoardWorkshopPage())),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SettingsSection(
                title: tr.pieces,
                icon: Icons.extension_outlined,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 12, 6, 12),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 12,
                      children: [
                        for (final p in PieceSet.all)
                          _PieceSetCard(
                            set: p,
                            selected: p.id == s.pieceSet &&
                                ShopService.instance.owns(p.product),
                            locked: !ShopService.instance.owns(p.product),
                            onTap: () {
                              if (ShopService.instance.owns(p.product)) {
                                set((x) => x.copyWith(pieceSet: p.id));
                              } else {
                                Navigator.of(context).push(MaterialPageRoute<void>(
                                  builder: (_) => const ShopPage(),
                                ));
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              SettingsSection(
                title: tr.animations,
                icon: Icons.animation,
                children: [
                  SwitchRow(
                    key: const Key('set_animations'),
                    title: tr.animations,
                    subtitle: tr.animationsSub,
                    value: s.animations,
                    onChanged: (v) => set((x) => x.copyWith(animations: v)),
                  ),
                  ChoiceRow<AnimationSpeed>(
                    title: tr.speed,
                    keyPrefix: 'speed',
                    enabled: s.animations,
                    values: AnimationSpeed.values,
                    selected: s.animationSpeed,
                    label: (v) => switch (v) {
                      AnimationSpeed.slow => tr.speedSlow,
                      AnimationSpeed.normal => tr.speedNormal,
                      AnimationSpeed.fast => tr.speedFast,
                    },
                    onSelected: (v) =>
                        set((x) => x.copyWith(animationSpeed: v)),
                  ),
                  ChoiceRow<PieceMotion>(
                    title: tx('Figuren-Bewegung', 'Piece movement'),
                    keyPrefix: 'motion',
                    enabled: s.animations,
                    values: PieceMotion.values,
                    selected: s.pieceMotion,
                    label: (v) => switch (v) {
                      PieceMotion.glide => tx('Gleiten', 'Glide'),
                      PieceMotion.walk => tx('Laufen', 'Walk'),
                    },
                    onSelected: (v) => set((x) => x.copyWith(pieceMotion: v)),
                  ),
                  SwitchRow(
                    key: const Key('set_game_show'),
                    title: tx('Spielanfang und Siegerehrung',
                        'Game opening and victory ceremony'),
                    subtitle: reducedMotionNote(context) ??
                        tx('Kurze Auftritte vor und nach der Partie. Antippen überspringt sie.',
                            'Short scenes before and after a game. Tap to skip them.'),
                    value: s.gameShow,
                    onChanged: (v) => set((x) => x.copyWith(gameShow: v)),
                  ),
                ],
              ),
              SettingsSection(
                title: tx('Klang', 'Sound'),
                icon: Icons.graphic_eq,
                children: [
                  ListTile(
                    key: const Key('open_sound_packs'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(tx('Klangpakete', 'Sound packs')),
                    subtitle: Text(service.soundPack.name),
                    trailing: Icon(Icons.chevron_right, color: AppColors.gold),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => const SoundPacksPage())),
                  ),
                ],
              ),
            ],
          )),
          ])),
        );
      },
    );
  }
}

/// Vorschau-Brett. Beim Umschalten auf „Laufen“ oder „Gleiten“ zieht der
/// schwarze Springer einmal, damit man den Unterschied sofort sieht.
class _PreviewBoard extends StatefulWidget {
  const _PreviewBoard({required this.position, required this.motion});

  final ChessPosition position;
  final PieceMotion motion;

  @override
  State<_PreviewBoard> createState() => _PreviewBoardState();
}

class _PreviewBoardState extends State<_PreviewBoard> {
  late ChessPosition _position = widget.position;
  ChessMove _last = ChessMove(parseSquare('f1'), parseSquare('c4'));
  int _count = 0;

  @override
  void didUpdateWidget(_PreviewBoard old) {
    super.didUpdateWidget(old);
    if (old.motion == widget.motion) return;
    final from = parseSquare('g8'), to = parseSquare('f6');
    // Erst zurückstellen (Sprung um 2 = ohne Animation), dann ziehen.
    setState(() {
      _position = widget.position;
      _count += 2;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _position = ChessPosition.fromFen(widget.position.toFen())
          ..play(from, to);
        _last = ChessMove(from, to);
        _count++;
      });
    });
  }

  @override
  Widget build(BuildContext context) => ChessBoard(
        key: const Key('preview_board'),
        position: _position,
        selected: _count == 0 ? parseSquare('g8') : null,
        lastMove: _last,
        moveCount: _count,
        interactive: false,
        onSquareTap: (_) {},
        onDragStart: (_) {},
        onDrop: (_, _) {},
      );
}

/// Kleines 3×3-Brettmuster mit Namen.
class _BoardSwatch extends StatelessWidget {
  const _BoardSwatch({
    required this.theme,
    required this.selected,
    required this.onTap,
    this.locked = false,
  });

  final BoardTheme theme;
  final bool selected;

  /// Shop-Design, noch nicht freigeschaltet.
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = tr.boardName(theme.nameDe, theme.nameEn);
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: InkWell(
        key: Key('board_${theme.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 92,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected
                        ? AppColors.gold
                        : AppColors.gold.withValues(alpha: 0.2),
                    width: selected ? 2.5 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: SizedBox(
                    width: 78,
                    height: 78,
                    child: BoardSurface(theme, squares: 3, small: true),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(children: [
                  if (locked)
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 3),
                        child: Icon(Icons.lock_outline, size: 13, color: AppColors.gold),
                      ),
                    ),
                  TextSpan(text: name),
                ]),
                key: locked ? Key('board_locked_${theme.id}') : null,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: selected
                      ? AppColors.gold
                      : locked
                          ? AppColors.textMuted
                          : AppColors.text,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Karte mit drei Beispielfiguren, Name, Autor und Lizenz.
class _PieceSetCard extends StatelessWidget {
  const _PieceSetCard({
    required this.set,
    required this.selected,
    required this.onTap,
    this.locked = false,
  });

  final PieceSet set;
  final bool selected;

  /// Shop-Satz, noch nicht freigeschaltet.
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final board = SettingsService.instance.board;
    final name = tx(set.name, set.nameEn ?? set.name);
    const samples = [
      Piece(PieceType.king, PieceColor.white),
      Piece(PieceType.queen, PieceColor.black),
      Piece(PieceType.knight, PieceColor.white),
    ];
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: InkWell(
        key: Key('pieces_${set.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 150,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          decoration: BoxDecoration(
            color: AppColors.surfaceLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AppColors.gold
                  : AppColors.gold.withValues(alpha: 0.2),
              width: selected ? 2.5 : 1,
            ),
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Row(
                  children: [
                    for (var i = 0; i < samples.length; i++)
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: ColoredBox(
                            color: i.isEven ? board.light : board.dark,
                            child: PieceView(samples[i],
                                size: 44, pieceSet: set),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (locked)
                    Padding(
                      key: Key('pieces_locked_${set.id}'),
                      padding: const EdgeInsets.only(right: 3),
                      child: Icon(Icons.lock_outline, size: 13, color: AppColors.gold),
                    ),
                  Flexible(
                    child: Text(name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: selected
                                ? AppColors.gold
                                : locked
                                    ? AppColors.textMuted
                                    : AppColors.text,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                  set.product != null
                      ? tx('Eigenes Design', 'Our own design')
                      : '${set.author} · ${set.license}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}
