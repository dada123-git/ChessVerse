import 'package:audioplayers/audioplayers.dart';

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
  Future<void> play(GameSound sound, double volume) async {
    final p = _player(sound);
    await p.stop();
    await p.play(AssetSource(sound.asset), volume: volume);
  }

  @override
  void dispose() {
    for (final p in _players.values) {
      p.dispose();
    }
    _players.clear();
  }
}
