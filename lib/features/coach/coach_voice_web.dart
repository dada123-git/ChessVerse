/// Sprachausgabe im Browser (Web Speech API, eingebaut, kostenlos).
library;

import 'dart:js_interop';

@JS('SpeechSynthesisUtterance')
extension type _Utterance._(JSObject _) implements JSObject {
  external factory _Utterance(String text);
  external set lang(String v);
  external set pitch(double v);
  external set rate(double v);
  external set volume(double v);
  external set voice(_Voice? v);
}

extension type _Voice._(JSObject _) implements JSObject {
  external String get lang;
  external String get name;
}

extension type _Synth._(JSObject _) implements JSObject {
  external void speak(_Utterance u);
  external void cancel();
  external JSArray<_Voice> getVoices();
}

@JS('speechSynthesis')
external _Synth? get _synth;

const _femaleHints = ['female', 'frau', 'anna', 'helena', 'hedda', 'katja', 'marlene', 'vicki', 'samantha', 'zira', 'susan', 'karen', 'google deutsch'];

void speak(String text,
    {required String lang,
    required double pitch,
    required double rate,
    required double volume,
    required bool female}) {
  try {
    final synth = _synth;
    if (synth == null) return;
    synth.cancel();
    final u = _Utterance(text)
      ..lang = lang
      ..pitch = pitch
      ..rate = rate
      ..volume = volume;
    // Passende Stimme der Sprache wählen (weiblich/männlich nach Namen).
    final voices = synth.getVoices().toDart
        .where((v) => v.lang.toLowerCase().startsWith(lang.substring(0, 2)))
        .toList();
    if (voices.isNotEmpty) {
      bool isFemale(_Voice v) => _femaleHints.any((h) => v.name.toLowerCase().contains(h));
      final match = voices.where((v) => isFemale(v) == female).toList();
      u.voice = (match.isNotEmpty ? match : voices).first;
    }
    synth.speak(u);
  } catch (_) {
    // Keine Sprachausgabe verfügbar: Text bleibt sichtbar.
  }
}

void stop() {
  try {
    _synth?.cancel();
  } catch (_) {}
}
