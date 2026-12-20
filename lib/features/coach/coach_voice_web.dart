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
  external void resume();
  external bool get speaking;
  external bool get pending;
  external JSArray<_Voice> getVoices();
}

@JS('speechSynthesis')
external _Synth? get _synth;

const _femaleHints = ['female', 'frau', 'anna', 'helena', 'hedda', 'katja', 'marlene', 'vicki', 'samantha', 'zira', 'susan', 'karen', 'google deutsch'];

int _token = 0;

void speak(String text,
    {required String lang,
    required double pitch,
    required double rate,
    required double volume,
    required bool female,
    int variant = 0,
    bool queue = false}) {
  try {
    final synth = _synth;
    if (synth == null) return;
    final busy = !queue && (synth.speaking || synth.pending);
    if (busy) synth.cancel();
    final token = queue ? _token : ++_token;
    // Chrome verschluckt Ansagen, die direkt nach cancel() kommen, und
    // bricht lange Ansagen nach ca. 15 s ab: kurz warten, in Sätze teilen.
    Future<void>.delayed(Duration(milliseconds: busy ? 120 : 0), () {
      if (token != _token) return;
      try {
        synth.resume();
        final voices = synth.getVoices().toDart
            .where((v) => v.lang.toLowerCase().replaceAll('_', '-').startsWith(lang.substring(0, 2)))
            .toList();
        _Voice? voice;
        if (voices.isNotEmpty) {
          bool isFemale(_Voice v) => _femaleHints.any((h) => v.name.toLowerCase().contains(h));
          final match = voices.where((v) => isFemale(v) == female).toList();
          final pool = match.isNotEmpty ? match : voices;
          // Jeder Trainer bekommt – wenn vorhanden – eine eigene Stimme.
          voice = pool[variant % pool.length];
        }
        final parts = RegExp(r'[^.!?]+[.!?]*')
            .allMatches(text)
            .map((m) => m.group(0)!.trim())
            .where((t) => t.isNotEmpty)
            .toList();
        for (final part in parts.isEmpty ? [text] : parts) {
          final u = _Utterance(part)
            ..lang = lang
            ..pitch = pitch
            ..rate = rate
            ..volume = volume;
          if (voice != null) u.voice = voice;
          synth.speak(u);
        }
      } catch (_) {}
    });
  } catch (_) {
    // Keine Sprachausgabe verfügbar: Text bleibt sichtbar.
  }
}

void stop() {
  _token++;
  try {
    _synth?.cancel();
  } catch (_) {}
}
