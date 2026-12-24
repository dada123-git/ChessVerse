import 'package:audioplayers/audioplayers.dart';

import '../settings/settings_service.dart';
import 'sound_packs.dart';
import 'sound_service.dart';

/// Echte Wiedergabe mit dem Paket audioplayers (bluefire.xyz, MIT).
/// Ein Player pro Sound, damit schnelle Züge sich nicht gegenseitig abbrechen.
class AudioPlayersBackend implements SoundBackend {
  final Map<GameSound, AudioPlayer> _players = {};

  AudioPlayer _player(GameSound s) => _players.putIfAbsent(s, () {
        final p = AudioPlayer(playerId: 'chessverse_${s.name}');
        p.setReleaseMode(ReleaseMode.stop);
        return p;
      });

  @override
  Future<void> play(GameSound sound, double volume, {SoundPack? pack}) async {
    final p = _player(sound);
    await p.stop();
    await p.play(AssetSource((pack ?? SettingsService.instance.soundPack).assetFor(sound)), volume: volume);
  }

  /// Ein Player je Datei. Die Datei bleibt geladen, damit der Schritt ohne
  /// Verzögerung kommt.
  final Map<String, Future<AudioPlayer>> _stepPlayers = {};

  @override
  Future<void> step(String asset, double volume) async {
    final p = await _stepPlayers.putIfAbsent(asset, () async {
      final p = AudioPlayer(playerId: 'chessverse_$asset');
      await p.setReleaseMode(ReleaseMode.stop);
      await p.setSource(AssetSource(asset));
      return p;
    });
    await p.stop();
    await p.setVolume(volume);
    await p.resume();
  }

  @override
  void dispose() {
    for (final f in _stepPlayers.values) {
      f.then((p) => p.dispose()).ignore();
    }
    _stepPlayers.clear();
    for (final p in _players.values) {
      p.dispose();
    }
    _players.clear();
  }
}
