/// Spielt die Sounds (Zug, Schlagen, Schach, Spielende).
///
/// Die Klänge sind selbst erzeugt (CC0), siehe assets/sounds/LICENSE.txt.
/// Das Abspielen übernimmt das Paket audioplayers (MIT).
library;

import 'package:flutter/foundation.dart';

import '../settings/settings_service.dart';
import 'sound_packs.dart';

enum GameSound {
  move('sounds/move.wav'),
  capture('sounds/capture.wav'),
  check('sounds/check.wav'),
  end('sounds/end.wav'),
  win('sounds/win.wav'),
  loss('sounds/loss.wav'),
  draw('sounds/draw.wav');

  const GameSound(this.asset);

  /// Pfad unter assets/.
  final String asset;
}

/// Technik zum Abspielen. In Tests: [SilentSoundBackend].
abstract class SoundBackend {
  Future<void> play(GameSound sound, double volume, {SoundPack? pack});

  /// Kurzer Schritt-Klang, [asset] = Pfad unter assets/.
  Future<void> step(String asset, double volume);
  void dispose() {}
}

/// Spielt nichts ab (Tests, oder wenn Sound nicht verfügbar ist).
class SilentSoundBackend implements SoundBackend {
  SilentSoundBackend();

  /// Zum Prüfen in Tests: was wäre gespielt worden?
  final List<GameSound> played = [];

  /// Schritt-Klänge laufender Figuren.
  final List<String> steps = [];

  @override
  Future<void> step(String asset, double volume) async => steps.add(asset);

  @override
  Future<void> play(GameSound sound, double volume, {SoundPack? pack}) async => played.add(sound);

  @override
  void dispose() {}
}

class SoundService {
  SoundService(this.backend);

  static SoundService instance = SoundService(SilentSoundBackend());

  final SoundBackend backend;

  /// Spielt [sound], wenn Sound in den Einstellungen an ist.
  /// [pack] nur zum Probehören, sonst gilt das eingestellte Klangpaket.
  Future<void> play(GameSound sound, {bool force = false, SoundPack? pack}) async {
    final s = SettingsService.instance.value;
    if (!force && !s.sound) return;
    if (s.volume <= 0) return;
    try {
      await backend.play(sound, s.volume, pack: pack);
    } catch (e) {
      // Ein fehlender Sound darf nie das Spiel stören.
      debugPrint('Sound nicht abspielbar: $e');
    }
  }

  /// Passender Sound für einen gerade gespielten Zug.
  Future<void> playForMove({
    required bool capture,
    required bool check,
    required bool gameOver,
  }) =>
      play(gameOver
          ? GameSound.end
          : check
              ? GameSound.check
              : capture
                  ? GameSound.capture
                  : GameSound.move);
}
