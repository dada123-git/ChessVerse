/// Schritt-Klänge laufender Figuren. Alle selbst erzeugt
/// (tool/make_sounds.py steps), keine fremden Aufnahmen.
library;

import 'package:flutter/foundation.dart';

import '../../core/l10n/strings.dart';
import '../board/chess_position.dart';
import '../settings/app_settings.dart';
import '../settings/settings_service.dart';
import 'sound_service.dart';

class WalkSounds {
  WalkSounds._();
  static final instance = WalkSounds._();

  /// Name für die Auswahl in den Einstellungen.
  static String label(WalkSound s) => switch (s) {
        WalkSound.off => tx('Aus', 'Off'),
        WalkSound.auto => tx('Passend zur Figur', 'Matches the piece'),
        WalkSound.wood => tx('Holz', 'Wood'),
        WalkSound.hooves => tx('Hufe', 'Hooves'),
        WalkSound.stone => tx('Stein', 'Stone'),
        WalkSound.armor => tx('Rüstung', 'Armor'),
        WalkSound.snow => tx('Schnee', 'Snow'),
        WalkSound.magic => tx('Zauber', 'Magic'),
      };

  /// „Passend zur Figur“: Pferd auf Hufen, Turm aus Stein, König und Dame in
  /// Rüstung, Läufer und Bauer auf Holz.
  static WalkSound resolve(WalkSound s, PieceType piece) =>
      s != WalkSound.auto
          ? s
          : switch (piece) {
              PieceType.knight => WalkSound.hooves,
              PieceType.rook => WalkSound.stone,
              PieceType.king || PieceType.queen => WalkSound.armor,
              PieceType.bishop || PieceType.pawn => WalkSound.wood,
            };

  /// Spielt den [n]-ten Schritt. Zwei Fassungen im Wechsel (links, rechts).
  Future<void> step(PieceType piece, int n) async {
    final s = SettingsService.instance.value;
    final sound = resolve(s.walkSound, piece);
    // Schleichen ist deutlich leiser.
    final quiet = s.pieceMotion == PieceMotion.sneak ? 0.45 : 1.0;
    final volume = s.volume * s.walkVolume * quiet;
    if (!s.sound || sound == WalkSound.off || volume <= 0) return;
    try {
      await SoundService.instance.backend
          .step('sounds/steps/${sound.name}_${n.isOdd ? 1 : 2}.wav', volume);
    } catch (e) {
      // Ein fehlender Sound darf nie das Spiel stören.
      debugPrint('Schritt nicht abspielbar: $e');
    }
  }
}
