/// Klangpakete: verschiedene Geräusche für Züge und Partieende.
/// Alle selbst erzeugt (tool/make_sounds.py), keine fremden Aufnahmen.
library;

import '../../core/l10n/strings.dart';
import 'sound_service.dart';

class SoundPack {
  const SoundPack(this.id, this._nameDe, this._nameEn, this._textDe, this._textEn, {this.product});

  final String id;
  final String _nameDe, _nameEn, _textDe, _textEn;

  /// Shop-Freischaltung; null = gratis.
  final String? product;

  String get name => tx(_nameDe, _nameEn);
  String get text => tx(_textDe, _textEn);

  /// Pfad unter assets/.
  String assetFor(GameSound s) =>
      id == classic.id ? s.asset : s.asset.replaceFirst('sounds/', 'sounds/$id/');

  static const classic = SoundPack('classic', 'Klassisch', 'Classic', 'Holz auf Holz', 'Wood on wood');

  static const all = <SoundPack>[
    classic,
    SoundPack('kristall', 'Kristall', 'Crystal', 'Helle Glastöne', 'Bright glass tones', product: 'premium'),
    SoundPack('samt', 'Samt', 'Velvet', 'Leise und weich', 'Quiet and soft', product: 'premium'),
    SoundPack('palast', 'Palast', 'Palace', 'Marmor und Glocken', 'Marble and bells', product: 'premium'),
    SoundPack('arcade', 'Arcade', 'Arcade', 'Wie am Spielautomaten', 'Like an arcade machine', product: 'premium'),
  ];

  static SoundPack byId(String id) => all.firstWhere((p) => p.id == id, orElse: () => classic);
}
