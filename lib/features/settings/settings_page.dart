import 'package:material_ui/material_ui.dart';

import '../coach/coach_service.dart';
import '../coach/coach_voice.dart';
import '../legal/legal_page.dart';
import '../coach/coaches.dart';

import '../online/chat_rules.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/app_info.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/royal_scaffold.dart';
import '../sound/sound_service.dart';
import 'app_settings.dart';
import 'settings_service.dart';
import 'settings_widgets.dart';
import 'piece_motion_page.dart';
import 'backup_section.dart';
import 'account_section.dart';

/// Einstellungen: Spiel, Sound, Sprache, Barrierefreiheit, Lizenzen.
/// Jede Änderung wird sofort gespeichert.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = SettingsService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final s = service.value;
        void set(AppSettings Function(AppSettings) f) => service.update(f);
        return RoyalScaffold(
          appBar: AppBar(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              PageHeader(
                overline: tr.settingsOverline,
                title: tr.settings,
                subtitle: tr.savedOnDevice,
              ),
              const SizedBox(height: 22),
              SettingsSection(
                title: tr.language,
                icon: Icons.translate,
                children: [
                  ChoiceRow<AppLanguage>(
                    title: tr.language,
                    keyPrefix: 'lang',
                    values: AppLanguage.values,
                    selected: s.language,
                    label: (l) => l.nativeName,
                    onSelected: (l) => set((x) => x.copyWith(language: l)),
                  ),
                ],
              ),
              SettingsSection(
                title: tr.game,
                icon: Icons.sports_esports_outlined,
                children: [
                  SwitchRow(
                    key: const Key('set_legal_moves'),
                    title: tr.legalMoves,
                    subtitle: tr.legalMovesSub,
                    value: s.showLegalMoves,
                    onChanged: (v) => set((x) => x.copyWith(showLegalMoves: v)),
                  ),
                  SwitchRow(
                    key: const Key('set_coordinates'),
                    title: tr.coordinates,
                    subtitle: tr.coordinatesSub,
                    value: s.showCoordinates,
                    onChanged: (v) =>
                        set((x) => x.copyWith(showCoordinates: v)),
                  ),
                  SwitchRow(
                    key: const Key('set_last_move'),
                    title: tr.lastMove,
                    subtitle: tr.lastMoveSub,
                    value: s.showLastMove,
                    onChanged: (v) => set((x) => x.copyWith(showLastMove: v)),
                  ),
                  SwitchRow(
                    key: const Key('set_auto_queen'),
                    title: tr.autoQueen,
                    subtitle: tr.autoQueenSub,
                    value: s.autoQueen,
                    onChanged: (v) => set((x) => x.copyWith(autoQueen: v)),
                  ),
                  const PieceMotionTile(),
                ],
              ),
              SettingsSection(
                title: tx('Online-Partien', 'Online games'),
                icon: Icons.public,
                children: [
                  ChoiceRow<ConfirmMoves>(
                    title: tx('Zug bestätigen (erst nach „Senden“ abschicken)',
                        'Confirm moves (send only after “Send”)'),
                    keyPrefix: 'confirm',
                    values: ConfirmMoves.values,
                    selected: s.confirmMoves,
                    label: (c) => switch (c) {
                      ConfirmMoves.never => tx('Nie', 'Never'),
                      ConfirmMoves.daily => tx('Nur Fernschach', 'Daily games only'),
                      ConfirmMoves.always => tx('Immer', 'Always'),
                    },
                    onSelected: (c) => set((x) => x.copyWith(confirmMoves: c)),
                  ),
                  SwitchRow(
                    key: const Key('set_premoves'),
                    title: tx('Zug vormerken', 'Premoves'),
                    subtitle: tx(
                        'Während der Gegner nachdenkt, schon den nächsten Zug wählen. '
                            'Er wird sofort gespielt, wenn er erlaubt ist.',
                        'Pick your next move while the opponent is thinking. '
                            'It is played at once if it is legal.'),
                    value: s.premoves,
                    onChanged: (v) => set((x) => x.copyWith(premoves: v)),
                  ),
                  SwitchRow(
                    key: const Key('set_free_chat'),
                    title: tx('Freier Chat', 'Free text chat'),
                    subtitle: tx(
                        'Eigene Nachrichten an Freunde und im Clan. Ab 13 Jahren.',
                        'Write your own messages to friends and in your clan. Ages 13 and up.'),
                    value: s.freeChat,
                    onChanged: (v) => v
                        ? Navigator.of(context).push(MaterialPageRoute<void>(
                            builder: (_) => const ChatRulesPage()))
                        : set((x) => x.copyWith(freeChat: false)),
                  ),
                ],
              ),
              SettingsSection(
                title: tr.sound,
                icon: Icons.volume_up_outlined,
                children: [
                  SwitchRow(
                    key: const Key('set_sound'),
                    title: tr.sound,
                    subtitle: tr.soundSub,
                    value: s.sound,
                    onChanged: (v) => set((x) => x.copyWith(sound: v)),
                  ),
                  Opacity(
                    opacity: s.sound ? 1 : 0.45,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(Icons.volume_down,
                              color: AppColors.textMuted, size: 20),
                          Expanded(
                            child: Slider(
                              key: const Key('set_volume'),
                              value: s.volume,
                              divisions: 10,
                              label: '${(s.volume * 100).round()} %',
                              semanticFormatterCallback: (v) =>
                                  '${tr.volume} ${(v * 100).round()} %',
                              activeColor: AppColors.gold,
                              inactiveColor:
                                  AppColors.gold.withValues(alpha: 0.2),
                              onChanged: s.sound
                                  ? (v) => set((x) => x.copyWith(volume: v))
                                  : null,
                            ),
                          ),
                          Text('${(s.volume * 100).round()} %',
                              style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(width: 4),
                          IconButton(
                            key: const Key('test_sound'),
                            tooltip: tr.testSound,
                            icon: Icon(Icons.play_circle_outline,
                                color: AppColors.gold),
                            onPressed: s.sound
                                ? () => SoundService.instance
                                    .play(GameSound.check)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SwitchRow(
                    key: const Key('set_coach_voice'),
                    title: tx('Trainerstimme', 'Coach voice'),
                    subtitle: tx('Trainer sprechen ihre Kommentare vor. Der Text steht immer auch da.',
                        'Coaches read their comments aloud. The text is always shown too.'),
                    value: s.coachVoice,
                    onChanged: (v) => set((x) => x.copyWith(coachVoice: v)),
                  ),
                  Opacity(
                    opacity: s.coachVoice ? 1 : 0.45,
                    child: Row(children: [
                      Icon(Icons.record_voice_over_outlined, color: AppColors.textMuted, size: 20),
                      Expanded(
                        child: Slider(
                          key: const Key('set_coach_volume'),
                          value: s.coachVolume,
                          divisions: 10,
                          label: '${(s.coachVolume * 100).round()} %',
                          activeColor: AppColors.gold,
                          inactiveColor: AppColors.gold.withValues(alpha: 0.2),
                          onChanged: s.coachVoice ? (v) => set((x) => x.copyWith(coachVolume: v)) : null,
                        ),
                      ),
                      Text('${(s.coachVolume * 100).round()} %',
                          style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 4),
                      IconButton(
                        key: const Key('test_coach_voice'),
                        tooltip: tx('Probe hören', 'Test'),
                        icon: Icon(Icons.play_circle_outline, color: AppColors.gold),
                        onPressed: s.coachVoice
                            ? () => CoachVoice.instance.say(
                                coachComment(CoachService.instance.persona, CoachMoment.start),
                                CoachService.instance.persona)
                            : null,
                      ),
                    ]),
                  ),
                ],
              ),
              SettingsSection(
                title: tr.accessibility,
                icon: Icons.accessibility_new,
                children: [
                  ChoiceRow<TextSize>(
                    title: tr.textSize,
                    keyPrefix: 'text',
                    values: TextSize.values,
                    selected: s.textSize,
                    label: (t) => switch (t) {
                      TextSize.normal => tr.textNormal,
                      TextSize.large => tr.textLarge,
                      TextSize.extraLarge => tr.textExtraLarge,
                    },
                    onSelected: (t) => set((x) => x.copyWith(textSize: t)),
                  ),
                  SwitchRow(
                    key: const Key('set_contrast'),
                    title: tr.highContrast,
                    subtitle: tr.highContrastSub,
                    value: s.highContrast,
                    onChanged: (v) => set((x) => x.copyWith(highContrast: v)),
                  ),
                ],
              ),
              const BackupSection(),
              const AccountSection(),
              SettingsSection(
                title: tr.about,
                icon: Icons.info_outline,
                children: [
                  ListTile(
                    key: const Key('app_author'),
                    contentPadding: EdgeInsets.zero,
                    leading: const BrandMark(size: 36),
                    title: Text(
                        tx('Entwickelt von ${AppInfo.author}',
                            'Developed by ${AppInfo.author}'),
                        style: TextStyle(
                            color: AppColors.text,
                            fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        '${AppInfo.name} · ${AppInfo.version}\n'
                        '${tx(AppInfo.copyright, AppInfo.copyrightEn)}',
                        style: TextStyle(color: AppColors.textMuted)),
                  ),
                  ListTile(
                    key: const Key('open_legal'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(tx('Impressum & Datenschutz', 'Imprint & privacy'),
                        style: TextStyle(
                            color: AppColors.text,
                            fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        tx('Wer hinter der App steht und was mit deinen Daten passiert',
                            'Who is behind the app and what happens to your data'),
                        style: TextStyle(color: AppColors.textMuted)),
                    trailing: Icon(Icons.chevron_right, color: AppColors.gold),
                    onTap: () => openLegalPage(context),
                  ),
                  ListTile(
                    key: const Key('open_licenses'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(tr.licenses,
                        style: TextStyle(
                            color: AppColors.text,
                            fontWeight: FontWeight.w600)),
                    subtitle: Text(tr.licensesSub,
                        style: TextStyle(color: AppColors.textMuted)),
                    trailing: Icon(Icons.chevron_right, color: AppColors.gold),
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: AppInfo.name,
                      applicationVersion: AppInfo.version,
                      applicationIcon: const BrandMark(size: 56),
                      applicationLegalese:
                          tx(AppInfo.copyright, AppInfo.copyrightEn),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Center(
                child: TextButton.icon(
                  key: const Key('reset_settings'),
                  icon: Icon(Icons.restart_alt, color: AppColors.gold),
                  label: Text(tr.resetSettings,
                      style: TextStyle(color: AppColors.gold)),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await service.reset();
                    messenger.showSnackBar(
                        SnackBar(content: Text(tr.resetDone)));
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
