/// Text als Datei speichern: im Browser als Download, sonst (noch) nicht.
library;

import 'save_text_stub.dart' if (dart.library.js_interop) 'save_text_web.dart' as impl;

/// true = Download gestartet.
bool saveTextFile(String text, {required String fileName}) => impl.saveTextFile(text, fileName);
