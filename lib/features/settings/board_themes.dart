/// Brett-Farbschemata und Figurensätze zum Auswählen.
library;

import 'package:material_ui/material_ui.dart';

/// Farben eines Schachbretts.
class BoardTheme {
  const BoardTheme({
    required this.id,
    required this.nameDe,
    required this.nameEn,
    required this.light,
    required this.dark,
    required this.lastMove,
    this.product,
    this.image,
  });

  /// Bild des ganzen Bretts (8×8 Felder, a1 dunkel). null = nur Farben.
  /// Wird bei hohem Kontrast weggelassen.
  final String? image;

  /// Kleine Fassung für Auswahl und Shop.
  String? get thumbnail => image?.replaceFirst('.webp', '_klein.webp');

  /// Shop-Freischaltung (z. B. 'pack_gala'); null = gratis.
  final String? product;

  final String id;
  final String nameDe;
  final String nameEn;
  final Color light;
  final Color dark;

  /// Markierung des letzten Zugs.
  final Color lastMove;

  /// Hoher Kontrast: Felder deutlicher getrennt.
  BoardTheme contrasted() => BoardTheme(
        id: id,
        nameDe: nameDe,
        nameEn: nameEn,
        light: Color.lerp(light, const Color(0xFFFFFFFF), 0.35)!,
        dark: Color.lerp(dark, const Color(0xFF000000), 0.25)!,
        lastMove: lastMove,
        product: product,
      );

  static const customId = 'custom';

  /// Eigenes Brett aus der Brett-Werkstatt.
  static BoardTheme custom(int light, int dark, int mark) => BoardTheme(
        id: customId,
        nameDe: 'Mein Brett',
        nameEn: 'My board',
        light: Color(light),
        dark: Color(dark),
        lastMove: Color(mark),
        product: 'premium',
      );

  static const royal = BoardTheme(
    id: 'royal',
    nameDe: 'Royal Gold',
    nameEn: 'Royal Gold',
    light: Color(0xFFE3D3AE),
    dark: Color(0xFF77634A),
    lastMove: Color(0xFFD4B477),
  );

  static const all = <BoardTheme>[
    royal,
    BoardTheme(
      id: 'ebony',
      nameDe: 'Ebenholz',
      nameEn: 'Ebony',
      light: Color(0xFFE6D8BD),
      dark: Color(0xFF3F3328),
      lastMove: Color(0xFFD4B477),
    ),
    BoardTheme(
      id: 'emerald',
      nameDe: 'Smaragd',
      nameEn: 'Emerald',
      light: Color(0xFFE9E5CC),
      dark: Color(0xFF4F7A5C),
      lastMove: Color(0xFFE2C46F),
    ),
    BoardTheme(
      id: 'sapphire',
      nameDe: 'Saphir',
      nameEn: 'Sapphire',
      light: Color(0xFFDDE3E8),
      dark: Color(0xFF4E6A8A),
      lastMove: Color(0xFFE0C27A),
    ),
    BoardTheme(
      id: 'bordeaux',
      nameDe: 'Bordeaux',
      nameEn: 'Bordeaux',
      light: Color(0xFFECDCCB),
      dark: Color(0xFF7D3641),
      lastMove: Color(0xFFE0B86A),
    ),
    BoardTheme(
      id: 'marble',
      nameDe: 'Marmor',
      nameEn: 'Marble',
      light: Color(0xFFEDEBE6),
      dark: Color(0xFF8D8983),
      lastMove: Color(0xFFD9B979),
    ),
    // Shop-Designs (nur Optik).
    BoardTheme(
      id: 'gala',
      nameDe: 'Gala-Nacht',
      nameEn: 'Gala night',
      light: Color(0xFFE8DDC4),
      dark: Color(0xFF26231F),
      lastMove: Color(0xFFE6C46B),
      product: 'pack_gala',
    ),
    BoardTheme(
      id: 'champagne',
      nameDe: 'Champagner',
      nameEn: 'Champagne',
      light: Color(0xFFF6EBD3),
      dark: Color(0xFFC2A36B),
      lastMove: Color(0xFFE9CF8A),
      product: 'pack_gala',
    ),
    BoardTheme(
      id: 'amethyst',
      nameDe: 'Amethyst',
      nameEn: 'Amethyst',
      light: Color(0xFFE7E0EC),
      dark: Color(0xFF6A4E86),
      lastMove: Color(0xFFE0C27A),
      product: 'pack_jewel',
    ),
    BoardTheme(
      id: 'obsidian',
      nameDe: 'Obsidian',
      nameEn: 'Obsidian',
      light: Color(0xFFBFC3C7),
      dark: Color(0xFF2E3136),
      lastMove: Color(0xFFD4B477),
      product: 'pack_jewel',
    ),
    // Bretter mit Bild (nur Optik).
    BoardTheme(
      id: 'nuss',
      nameDe: 'Nussbaum',
      nameEn: 'Walnut',
      light: Color(0xFFE9C48C),
      dark: Color(0xFF5C3921),
      lastMove: Color(0xFFE2B65A),
      product: 'pack_court',
      image: 'assets/boards/nuss.webp',
    ),
    BoardTheme(
      id: 'carrara',
      nameDe: 'Carrara',
      nameEn: 'Carrara',
      light: Color(0xFFE9E7E1),
      dark: Color(0xFF465651),
      lastMove: Color(0xFFDDB96A),
      product: 'pack_court',
      image: 'assets/boards/carrara.webp',
    ),
    BoardTheme(
      id: 'pergament',
      nameDe: 'Pergament',
      nameEn: 'Parchment',
      light: Color(0xFFE9D9B0),
      dark: Color(0xFFA6814D),
      lastMove: Color(0xFFE3A33C),
      product: 'pack_court',
      image: 'assets/boards/pergament.webp',
    ),
    BoardTheme(
      id: 'jade',
      nameDe: 'Jade',
      nameEn: 'Jade',
      light: Color(0xFFDFE4CD),
      dark: Color(0xFF286852),
      lastMove: Color(0xFFE2C46F),
      product: 'pack_nature',
      image: 'assets/boards/jade.webp',
    ),
    BoardTheme(
      id: 'rose',
      nameDe: 'Roségold',
      nameEn: 'Rose gold',
      light: Color(0xFFF7E8DE),
      dark: Color(0xFFBC8074),
      lastMove: Color(0xFFE8B04A),
      product: 'pack_nature',
      image: 'assets/boards/rose.webp',
    ),
    BoardTheme(
      id: 'nacht',
      nameDe: 'Sternennacht',
      nameEn: 'Starry night',
      light: Color(0xFFCCD4E7),
      dark: Color(0xFF24315E),
      lastMove: Color(0xFFE0C27A),
      product: 'pack_nature',
      image: 'assets/boards/nacht.webp',
    ),
    BoardTheme(
      id: 'nord',
      nameDe: 'Nordlicht',
      nameEn: 'Northern lights',
      light: Color(0xFFD8E3EE),
      dark: Color(0xFF2C4A77),
      lastMove: Color(0xFFF0C95A),
      product: 'pack_nature',
      image: 'assets/boards/nord.webp',
    ),
    BoardTheme(
      id: 'gletscher',
      nameDe: 'Gletscher',
      nameEn: 'Glacier',
      light: Color(0xFFE9F4F8),
      dark: Color(0xFF699EB8),
      lastMove: Color(0xFFF0C95A),
      product: 'pack_nature',
      image: 'assets/boards/gletscher.webp',
    ),
    BoardTheme(
      id: 'neonstadt',
      nameDe: 'Neonstadt',
      nameEn: 'Neon city',
      light: Color(0xFF575D9F),
      dark: Color(0xFF1B2447),
      lastMove: Color(0xFFFF3FA4),
      product: 'pack_play',
      image: 'assets/boards/neonstadt.webp',
    ),
    BoardTheme(
      id: 'lava',
      nameDe: 'Lava',
      nameEn: 'Lava',
      light: Color(0xFFC9B7A9),
      dark: Color(0xFF3E231A),
      lastMove: Color(0xFFFFB347),
      product: 'pack_play',
      image: 'assets/boards/lava.webp',
    ),
    BoardTheme(
      id: 'fliesen',
      nameDe: 'Fliesen',
      nameEn: 'Tiles',
      light: Color(0xFFECF0F5),
      dark: Color(0xFF3C6AB2),
      lastMove: Color(0xFFF0C860),
      product: 'pack_art',
      image: 'assets/boards/fliesen.webp',
    ),
    BoardTheme(
      id: 'schiefer',
      nameDe: 'Schiefertafel',
      nameEn: 'Slate',
      light: Color(0xFFA1ADAA),
      dark: Color(0xFF313D3E),
      lastMove: Color(0xFFF0C95A),
      product: 'pack_art',
      image: 'assets/boards/schiefer.webp',
    ),
    BoardTheme(
      id: 'samt',
      nameDe: 'Roter Samt',
      nameEn: 'Red velvet',
      light: Color(0xFFE2CFAF),
      dark: Color(0xFF731D2B),
      lastMove: Color(0xFFE8BE5C),
      product: 'pack_art',
      image: 'assets/boards/samt.webp',
    ),
    BoardTheme(
      id: 'galaxie',
      nameDe: 'Galaxie',
      nameEn: 'Galaxy',
      light: Color(0xFFD1B9E5),
      dark: Color(0xFF3E1B59),
      lastMove: Color(0xFFFFD45E),
      product: 'pack_fantasy',
      image: 'assets/boards/galaxie.webp',
    ),
    BoardTheme(
      id: 'zuckerguss',
      nameDe: 'Zuckerguss',
      nameEn: 'Icing',
      light: Color(0xFFFFF5F8),
      dark: Color(0xFFEA9BB5),
      lastMove: Color(0xFFFFD34D),
      product: 'pack_fantasy',
      image: 'assets/boards/zuckerguss.webp',
    ),
    BoardTheme(
      id: 'platine',
      nameDe: 'Platine',
      nameEn: 'Circuit board',
      light: Color(0xFFC1D4B7),
      dark: Color(0xFF144B33),
      lastMove: Color(0xFFE8C25A),
      product: 'pack_fantasy',
      image: 'assets/boards/platine.webp',
    ),
    BoardTheme(
      id: 'sternenflug',
      nameDe: 'Sternenflug',
      nameEn: 'Star flight',
      light: Color(0xFFBFCEE2),
      dark: Color(0xFF111C35),
      lastMove: Color(0xFFFFC34D),
      product: 'pack_adventure',
      image: 'assets/boards/sternenflug.webp',
    ),
    BoardTheme(
      id: 'spuknacht',
      nameDe: 'Spuknacht',
      nameEn: 'Spooky night',
      light: Color(0xFFD2C4E5),
      dark: Color(0xFF372155),
      lastMove: Color(0xFFF0C94E),
      product: 'pack_adventure',
      image: 'assets/boards/spuknacht.webp',
    ),
    BoardTheme(
      id: 'karibik',
      nameDe: 'Karibik',
      nameEn: 'Caribbean',
      light: Color(0xFFF2E4BE),
      dark: Color(0xFF27899A),
      lastMove: Color(0xFFE8B548),
      product: 'pack_adventure',
      image: 'assets/boards/karibik.webp',
    ),
    BoardTheme(
      id: 'spielkarten',
      nameDe: 'Spielkarten',
      nameEn: 'Playing cards',
      light: Color(0xFFF8F1E6),
      dark: Color(0xFFB42E47),
      lastMove: Color(0xFFE3B04B),
      product: 'pack_legends',
      image: 'assets/boards/spielkarten.webp',
    ),
    BoardTheme(
      id: 'tempel',
      nameDe: 'Tempel',
      nameEn: 'Temple',
      light: Color(0xFFF3EADA),
      dark: Color(0xFFAB5936),
      lastMove: Color(0xFFF0C24A),
      product: 'pack_legends',
      image: 'assets/boards/tempel.webp',
    ),
    BoardTheme(
      id: 'fjord',
      nameDe: 'Fjord',
      nameEn: 'Fjord',
      light: Color(0xFFDBE3E4),
      dark: Color(0xFF385962),
      lastMove: Color(0xFFE0B04E),
      product: 'pack_legends',
      image: 'assets/boards/fjord.webp',
    ),
  ];

  static BoardTheme byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => royal);
}

/// Ein Figurensatz (Bilder in assets/pieces/…).
class PieceSet {
  const PieceSet({
    required this.id,
    required this.name,
    required this.folder,
    required this.author,
    required this.license,
    this.nameEn,
    this.product,
    this.ext = 'png',
  });

  final String id;
  final String name;

  /// Englischer Name, falls anders.
  final String? nameEn;

  /// Shop-Freischaltung (z. B. 'pack_court'); null = gratis.
  final String? product;

  /// Dateiendung der Bilder.
  final String ext;

  /// Ordner unter assets/ mit wK.png, bQ.png usw.
  final String folder;
  final String author;
  final String license;

  static const celtic = PieceSet(
    id: 'celtic',
    name: 'Celtic',
    folder: 'assets/pieces',
    author: 'Maurizio Monge',
    license: 'MIT',
  );

  static const all = <PieceSet>[
    celtic,
    PieceSet(
      id: 'fantasy',
      name: 'Fantasy',
      folder: 'assets/pieces/fantasy',
      author: 'Maurizio Monge',
      license: 'MIT',
    ),
    PieceSet(
      id: 'chessnut',
      name: 'Chessnut',
      folder: 'assets/pieces/chessnut',
      author: 'Alexis Luengas',
      license: 'Apache 2.0',
    ),
    // Eigene Sätze (nur Optik), gezeichnet für ChessRegent.
    PieceSet(
      id: 'regent',
      name: 'Regent',
      nameEn: 'Regent',
      folder: 'assets/pieces/regent',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_court',
      ext: 'webp',
    ),
    PieceSet(
      id: 'deco',
      name: 'Art déco',
      nameEn: 'Art deco',
      folder: 'assets/pieces/deco',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_court',
      ext: 'webp',
    ),
    PieceSet(
      id: 'siegel',
      name: 'Siegel',
      nameEn: 'Seal',
      folder: 'assets/pieces/siegel',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_court',
      ext: 'webp',
    ),
    PieceSet(
      id: 'ritterhof',
      name: 'Ritterhof',
      nameEn: 'Knights’ court',
      folder: 'assets/pieces/ritterhof',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_court',
      ext: 'webp',
    ),
    PieceSet(
      id: 'kristall',
      name: 'Kristall',
      nameEn: 'Crystal',
      folder: 'assets/pieces/kristall',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_nature',
      ext: 'webp',
    ),
    PieceSet(
      id: 'edelholz',
      name: 'Edelholz',
      nameEn: 'Fine wood',
      folder: 'assets/pieces/edelholz',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_nature',
      ext: 'webp',
    ),
    PieceSet(
      id: 'atelier',
      name: 'Atelier',
      nameEn: 'Atelier',
      folder: 'assets/pieces/atelier',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_play',
      ext: 'webp',
    ),
    PieceSet(
      id: 'neon',
      name: 'Neon',
      nameEn: 'Neon',
      folder: 'assets/pieces/neon',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_play',
      ext: 'webp',
    ),
    PieceSet(
      id: 'pixel',
      name: 'Pixel',
      nameEn: 'Pixel',
      folder: 'assets/pieces/pixel',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_play',
      ext: 'webp',
    ),
    PieceSet(
      id: 'katzenhof',
      name: 'Katzenhof',
      nameEn: 'Cat court',
      folder: 'assets/pieces/katzenhof',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_play',
      ext: 'webp',
    ),
    PieceSet(
      id: 'porzellan',
      name: 'Porzellan',
      nameEn: 'Porcelain',
      folder: 'assets/pieces/porzellan',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_art',
      ext: 'webp',
    ),
    PieceSet(
      id: 'skizze',
      name: 'Skizze',
      nameEn: 'Sketch',
      folder: 'assets/pieces/skizze',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_art',
      ext: 'webp',
    ),
    PieceSet(
      id: 'buntglas',
      name: 'Buntglas',
      nameEn: 'Stained glass',
      folder: 'assets/pieces/buntglas',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_art',
      ext: 'webp',
    ),
    PieceSet(
      id: 'weltraum',
      name: 'Weltraum',
      nameEn: 'Space',
      folder: 'assets/pieces/weltraum',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_fantasy',
      ext: 'webp',
    ),
    PieceSet(
      id: 'zucker',
      name: 'Zuckerbäcker',
      nameEn: 'Confectioner',
      folder: 'assets/pieces/zucker',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_fantasy',
      ext: 'webp',
    ),
    PieceSet(
      id: 'roboter',
      name: 'Roboter',
      nameEn: 'Robots',
      folder: 'assets/pieces/roboter',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_fantasy',
      ext: 'webp',
    ),
    PieceSet(
      id: 'flotte',
      name: 'Raumflotte',
      nameEn: 'Star fleet',
      folder: 'assets/pieces/flotte',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_adventure',
      ext: 'webp',
    ),
    PieceSet(
      id: 'wunderland',
      name: 'Wunderland',
      nameEn: 'Wonderland',
      folder: 'assets/pieces/wunderland',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_legends',
      ext: 'webp',
    ),
    PieceSet(
      id: 'olymp',
      name: 'Olymp',
      nameEn: 'Olympus',
      folder: 'assets/pieces/olymp',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_legends',
      ext: 'webp',
    ),
    PieceSet(
      id: 'wikinger',
      name: 'Wikinger',
      nameEn: 'Vikings',
      folder: 'assets/pieces/wikinger',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_legends',
      ext: 'webp',
    ),
    PieceSet(
      id: 'gruselschloss',
      name: 'Gruselschloss',
      nameEn: 'Haunted castle',
      folder: 'assets/pieces/gruselschloss',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_adventure',
      ext: 'webp',
    ),
    PieceSet(
      id: 'piraten',
      name: 'Piratenbucht',
      nameEn: 'Pirate cove',
      folder: 'assets/pieces/piraten',
      author: 'ChessRegent',
      license: 'eigenes Design',
      product: 'pack_adventure',
      ext: 'webp',
    ),
  ];

  static PieceSet byId(String id) =>
      all.firstWhere((p) => p.id == id, orElse: () => celtic);
}

/// Zeichnet die leeren Felder: Farben sofort, darüber das Bild, sobald es
/// geladen ist. [squares] = Felder pro Seite für Bretter ohne Bild.
class BoardSurface extends StatelessWidget {
  const BoardSurface(this.theme,
      {super.key, this.squares = 8, this.small = false});

  final BoardTheme theme;
  final int squares;

  /// Kleine Bildfassung (Auswahl, Shop).
  final bool small;

  @override
  Widget build(BuildContext context) {
    final image = small ? theme.thumbnail : theme.image;
    return CustomPaint(
      painter:
          _CheckerPainter(theme.light, theme.dark, image == null ? squares : 8),
      child: image == null
          ? const SizedBox.expand()
          : Image.asset(
              image,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => const SizedBox.expand(),
            ),
    );
  }
}

class _CheckerPainter extends CustomPainter {
  const _CheckerPainter(this.light, this.dark, this.n);
  final Color light;
  final Color dark;
  final int n;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = light);
    final p = Paint()..color = dark;
    final w = size.width / n, h = size.height / n;
    for (var r = 0; r < n; r++) {
      for (var c = 0; c < n; c++) {
        if ((r + c).isOdd) canvas.drawRect(Rect.fromLTWH(c * w, r * h, w, h), p);
      }
    }
  }

  @override
  bool shouldRepaint(_CheckerPainter old) =>
      old.light != light || old.dark != dark || old.n != n;
}
