/// Bild teilen: im Browser über das Teilen-Menü des Handys (Web Share API),
/// sonst als Download. Auf anderen Plattformen (noch) nicht möglich.
library;

import 'dart:typed_data';

import 'share_image_stub.dart' if (dart.library.js_interop) 'share_image_web.dart' as impl;

/// Was beim Teilen passiert ist.
enum ShareOutcome { shared, cancelled, downloaded, unsupported, failed }

Future<ShareOutcome> shareImage(Uint8List png, {required String fileName, required String text}) =>
    impl.shareImage(png, fileName: fileName, text: text);
