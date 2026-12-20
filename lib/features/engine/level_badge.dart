/// Abzeichen für die Computer- und Coach-Stufen.
///
/// Jede der 9 Stufen hat einen eigenen Namen (Entscheidung M, 20.12.2026):
/// Royal Holz, Royal Eisen, dann Royal Copper, Royal Bronze bis Royal Diamond. Die Namen sind Stufen-
/// namen und richten sich nicht nach den Elo-Grenzen der Profil-Ränge
/// (gegen den Computer gibt es seit 0.86 keine Elo mehr).
/// Royal Master, Royal Imperial und ChessRegent Legend gibt es nur online.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../rating/royal_rank.dart';

/// Rang-Form je Stufe (Index 0 = Stufe 1). Holz und Eisen nutzen die
/// Kupfer-Form in eigener Farbe.
const List<RoyalRank> _levelShapes = [
  RoyalRank.copper,
  RoyalRank.copper,
  RoyalRank.copper,
  RoyalRank.bronze,
  RoyalRank.silver,
  RoyalRank.gold,
  RoyalRank.platinum,
  RoyalRank.emerald,
  RoyalRank.diamond,
];

const Color kWoodColor = Color(0xFF6E4B2A);
const Color kIronColor = Color(0xFF7D858C);

/// Abzeichen für Stufe [number] (1–9).
Widget levelBadge(int number, {double size = 16}) {
  final i = (number - 1).clamp(0, _levelShapes.length - 1);
  return RankBadge(
    rank: _levelShapes[i],
    size: size,
    tint: i == 0 ? kWoodColor : (i == 1 ? kIronColor : null),
    label: i == 0 ? tx('Royal Holz', 'Royal Wood') : (i == 1 ? tx('Royal Eisen', 'Royal Iron') : null),
  );
}
