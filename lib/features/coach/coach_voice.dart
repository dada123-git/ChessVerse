/// Sprachausgabe der Trainer. Im Browser über die eingebaute
/// Sprachsynthese (kein Dienst, keine Kosten), sonst stumm. Der Text
/// erscheint immer auch als Sprechblase; die Sprache läuft nebenbei und
/// bremst nichts aus.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/theme/app_colors.dart';
import '../settings/settings_service.dart';
import 'coach_service.dart';
import 'coaches.dart';
import 'coach_voice_stub.dart' if (dart.library.js_interop) 'coach_voice_web.dart' as impl;

class CoachVoice {
  CoachVoice._();
  static CoachVoice instance = CoachVoice._();

  /// In Tests abschaltbar.
  static bool enabled = true;

  /// Zuletzt gesprochener Text (für Tests).
  String? lastSpoken;

  /// [queue] = an die laufende Ansage anhängen statt sie abzubrechen.
  void say(String text, Persona p, {bool queue = false}) {
    final s = SettingsService.instance.value;
    if (!enabled || !s.coachVoice || s.coachVolume <= 0) return;
    lastSpoken = text;
    final prof = p.profile;
    impl.speak(text,
        lang: AppStrings.current is StringsDe ? 'de-DE' : 'en-US',
        pitch: prof.pitch,
        rate: prof.rate,
        volume: s.coachVolume,
        female: prof.female,
        variant: p.index,
        queue: queue);
  }

  /// Aktuelle Ansage überspringen.
  void skip() => impl.stop();
}

/// Sprechblase eines Trainers mit Porträt, Stumm- und Überspringen-Knopf.
class CoachBubble extends StatelessWidget {
  const CoachBubble({super.key, required this.persona, required this.text});
  final Persona persona;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SettingsService.instance,
      builder: (context, _) {
        final on = SettingsService.instance.value.coachVoice;
        return Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            key: const Key('coach_bubble'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CoachAvatar(persona, size: 38),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
                  ),
                  child: Text(text,
                      key: const Key('coach_text'),
                      style: const TextStyle(fontSize: 13.5, height: 1.3)),
                ),
              ),
              IconButton(
                key: const Key('coach_voice_toggle'),
                tooltip: on ? tx('Stimme aus', 'Voice off') : tx('Stimme an', 'Voice on'),
                icon: Icon(on ? Icons.volume_up_outlined : Icons.volume_off_outlined, size: 20),
                color: AppColors.gold,
                onPressed: () {
                  if (on) CoachVoice.instance.skip();
                  SettingsService.instance.update((s) => s.copyWith(coachVoice: !on));
                },
              ),
              if (on)
                IconButton(
                  key: const Key('coach_skip'),
                  tooltip: tx('Überspringen', 'Skip'),
                  icon: const Icon(Icons.skip_next_outlined, size: 20),
                  color: AppColors.textMuted,
                  onPressed: CoachVoice.instance.skip,
                ),
            ],
          ),
        );
      },
    );
  }
}
