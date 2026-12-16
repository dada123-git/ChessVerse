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
  });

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
  });

  final String id;
  final String name;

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
  ];

  static PieceSet byId(String id) =>
      all.firstWhere((p) => p.id == id, orElse: () => celtic);
}
