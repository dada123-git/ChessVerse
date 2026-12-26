/// Der „Kopf“ des Trainers: wertet Züge anhand der echten Brettstellung
/// und der Engine-Bewertung aus und formuliert daraus konkrete Kommentare
/// (was ist passiert, warum, was wäre besser). Es wird nur behauptet, was
/// sich aus Stellung oder Engine sicher ablesen lässt.
library;

import 'dart:math';

import '../../core/l10n/strings.dart';
import '../board/chess_position.dart';
import '../engine/chess_engine.dart';
import '../analysis/pgn_import.dart';
import '../library/library_content.dart';
import 'coach_insight.dart';

/// Güte eines Zuges (Verlust gegenüber dem besten Zug).
enum MoveQuality { best, good, inaccuracy, mistake, blunder }

/// Farbe eines Stichpunkts im Lernbereich.
enum CoachTone { good, info, warn, bad }

/// Wiederkehrende Schwächen, die der Trainer sich merkt.
enum Weakness {
  hangingPiece('Ungeschützte Figuren', 'Unprotected pieces'),
  earlyQueen('Zu frühe Damenentwicklung', 'Developing the queen too early'),
  missedCheck('Übersehene Schachgebote und Matts', 'Missed checks and mates'),
  kingSafety('Königssicherheit', 'King safety'),
  pawnStructure('Bauernstruktur', 'Pawn structure'),
  missedTactic('Verpasste taktische Chancen', 'Missed tactical chances'),
  endgame('Fehler im Endspiel', 'Endgame mistakes');

  const Weakness(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

class CoachPoint {
  const CoachPoint(this.tone, this.label, this.text);
  final CoachTone tone;
  final String label;
  final String text;
}

/// Rückmeldung des Trainers zu einem Zug.
class CoachFeedback {
  const CoachFeedback({
    required this.headline,
    required this.tone,
    this.quality,
    this.points = const [],
    this.weaknesses = const {},
    this.offerCorrection = false,
    this.better,
    this.hiddenBetter,
    this.kind,
    this.dangerSquare,
    this.threat,
    this.evalAfter,
  });
  final String headline;
  final CoachTone tone;
  final MoveQuality? quality;
  final List<CoachPoint> points;
  final Set<Weakness> weaknesses;
  final bool offerCorrection;
  final ChessMove? better;

  /// Erklärung des besseren Zuges – erst auf Wunsch sichtbar, damit der
  /// Spieler zuerst selbst nachdenkt.
  final CoachPoint? hiddenBetter;

  /// Art des Fehlers (null bei guten Zügen) – sagt WAS schiefging, nicht
  /// welcher Zug besser ist.
  final ErrorKind? kind;

  /// Feld, das auf dem Brett rot markiert wird (z. B. die verlorene Figur).
  final int? dangerSquare;

  /// Gefährlichste Antwort des Coaches nach einem Fehler (roter Pfeil).
  final ChessMove? threat;

  /// Pfeile auf dem Brett zeigen (grün = besser, rot = Gefahr).
  bool get showArrows => quality != null && quality!.index >= MoveQuality.inaccuracy.index;

  /// Stellungsbewertung nach dem Zug (Sicht Spieler, Hundertstel-Bauern).
  final int? evalAfter;

  /// Gesprochene Fassung: Überschrift und der wichtigste Stichpunkt.
  String get spoken =>
      [headline, ...points.where((p) => p.tone != CoachTone.info || (p.label != tx('Was heißt das?', 'What does it mean?') && p.label != tx('Pfeile', 'Arrows'))).take(3).map((p) => p.text)].join(' ');
}

/// Hinweis in einer Stufe (1 klein … 4 Lösung).
class CoachHint {
  const CoachHint(this.stage, this.text, {this.mark, this.arrow});
  final int stage;
  final String text;
  final int? mark;
  final ChessMove? arrow;
}

const _mateBound = ChessEngine.mateScore - 1000;

int pieceValue(PieceType t) => switch (t) {
      PieceType.pawn => 1,
      PieceType.knight || PieceType.bishop => 3,
      PieceType.rook => 5,
      PieceType.queen => 9,
      PieceType.king => 0,
    };

bool _fem(PieceType t) => t == PieceType.queen;

String _nounDe(PieceType t) => switch (t) {
      PieceType.pawn => 'Bauer',
      PieceType.knight => 'Springer',
      PieceType.bishop => 'Läufer',
      PieceType.rook => 'Turm',
      PieceType.queen => 'Dame',
      PieceType.king => 'König',
    };

String _nounEn(PieceType t) => t.name;

String _noun(PieceType t) => tx(_nounDe(t), _nounEn(t));

/// „dein Springer“ / „deinen Springer“ / „deine Dame“.
String yourP(PieceType t, {bool acc = false}) {
  final n = t == PieceType.pawn && acc ? 'Bauern' : _nounDe(t);
  return tx('${_fem(t) ? 'deine' : acc ? 'deinen' : 'dein'} $n', 'your ${_nounEn(t)}');
}

String myP(PieceType t, {bool acc = false}) {
  final n = t == PieceType.pawn && acc ? 'Bauern' : _nounDe(t);
  return tx('${_fem(t) ? 'meine' : acc ? 'meinen' : 'mein'} $n', 'my ${_nounEn(t)}');
}

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String sq(int s) => squareName(s);

/// Zug in Anzeige-Notation.
String moveText(ChessPosition p, ChessMove m) => moveWords(p, m);

/// Zug in Klartext, z. B. „Springer von b1 nach c3“ (für Einsteiger
/// verständlicher als die Kurzschrift „Sc3“).
String moveWords(ChessPosition p, ChessMove m) {
  final piece = p.pieceAt(m.from);
  if (piece == null) return san(p.notation(m));
  final after = p.after(m);
  final check = after.isCheckmate
      ? tx(' – Schachmatt', ' – checkmate')
      : after.isInCheck(after.sideToMove)
          ? tx(' mit Schach', ' with check')
          : '';
  if (m.isCastling) {
    return '${m.castleKingSide ? tx('kurze Rochade (König nach g-Linie)', 'short castling (king to the g-file)') : tx('lange Rochade (König nach c-Linie)', 'long castling (king to the c-file)')}$check';
  }
  final name = _cap(_noun(piece.type));
  final cap = m.captured;
  final core = cap != null
      ? tx('$name von ${sq(m.from)} schlägt ${_noun(cap.type) == 'Dame' ? 'die' : 'den'} ${cap.type == PieceType.pawn ? 'Bauern' : _noun(cap.type)} auf ${sq(m.to)}',
          '$name from ${sq(m.from)} takes the ${_noun(cap.type)} on ${sq(m.to)}')
      : tx('$name von ${sq(m.from)} nach ${sq(m.to)}', '$name from ${sq(m.from)} to ${sq(m.to)}');
  final promo = m.promotion == null
      ? ''
      : tx(' (wird zur ${_noun(m.promotion!)})', ' (promotes to a ${_noun(m.promotion!)})');
  return '$core$promo$check';
}

/// Alle legalen Schlagzüge, die [color] in [p] hätte (auch wenn die andere
/// Seite am Zug ist).
List<ChessMove> capturesFor(ChessPosition p, PieceColor color) {
  final pos = p.sideToMove == color ? p : _withSide(p, color);
  if (pos == null) return const [];
  return [
    for (final m in pos.legalMoves)
      if (m.captured != null && m.captured!.type != PieceType.king) m
  ];
}

ChessPosition? _withSide(ChessPosition p, PieceColor color) {
  try {
    final f = p.toFen().split(' ');
    f[1] = color == PieceColor.white ? 'w' : 'b';
    f[3] = '-';
    if (f.length > 2) f[2] = '-';
    return ChessPosition.fromFen(f.join(' '));
  } catch (_) {
    return null;
  }
}

/// Figur von [color] auf [square] hängt: angegriffen und ungedeckt oder
/// von einer billigeren Figur angegriffen.
class Loose {
  const Loose(this.square, this.piece, this.attacker);
  final int square;
  final Piece piece;
  final ChessMove attacker;
}

List<Loose> loosePieces(ChessPosition p, PieceColor color) {
  final result = <Loose>[];
  final byTarget = <int, List<ChessMove>>{};
  for (final m in capturesFor(p, color.opposite)) {
    if (m.isEnPassant) continue;
    byTarget.putIfAbsent(m.to, () => []).add(m);
  }
  for (final e in byTarget.entries) {
    final piece = p.pieceAt(e.key);
    if (piece == null || piece.color != color) continue;
    final defended = p.isAttacked(e.key, color);
    ChessMove? cheapest;
    var cheapVal = 99;
    for (final m in e.value) {
      final v = pieceValue(p.pieceAt(m.from)!.type);
      final vv = p.pieceAt(m.from)!.type == PieceType.king ? 100 : v;
      if (vv < cheapVal) {
        cheapVal = vv;
        cheapest = m;
      }
    }
    if (cheapest == null) continue;
    if (cheapVal == 100 && defended) continue; // König darf nicht schlagen
    if (!defended || cheapVal < pieceValue(piece.type)) {
      result.add(Loose(e.key, piece, cheapest));
    }
  }
  result.sort((a, b) => pieceValue(b.piece.type).compareTo(pieceValue(a.piece.type)));
  return result;
}

/// Figuren (Wert ≥ 3 oder König), die die Figur auf [from] in [p] angreift.
List<int> _targetsOf(ChessPosition p, int from) {
  final piece = p.pieceAt(from);
  if (piece == null) return const [];
  final targets = <int>[];
  for (final m in capturesFor(p, piece.color)) {
    if (m.from == from && pieceValue(m.captured!.type) >= 3) targets.add(m.to);
  }
  return targets;
}

bool _pseudoHitsKing(ChessPosition p, int from, int king) {
  // Prüft grob: Nach Entfernen dieser Figur wäre kein Schach mehr.
  try {
    final f = p.toFen().split(' ');
    final rows = <List<String>>[];
    for (final r in f[0].split('/')) {
      final row = <String>[];
      for (final ch in r.split('')) {
        final n = int.tryParse(ch);
        if (n != null) {
          row.addAll(List.filled(n, '1'));
        } else {
          row.add(ch);
        }
      }
      rows.add(row);
    }
    rows[7 - rankOf(from)][fileOf(from)] = '1';
    final fen = rows.map((r) {
      final b = StringBuffer();
      var e = 0;
      for (final c in r) {
        if (c == '1') {
          e++;
        } else {
          if (e > 0) b.write(e);
          e = 0;
          b.write(c);
        }
      }
      if (e > 0) b.write(e);
      return b.toString();
    }).join('/');
    final pos = ChessPosition.fromFen('$fen ${f[1]} - - 0 1');
    final kingPiece = p.pieceAt(king)!;
    return !pos.isInCheck(kingPiece.color);
  } catch (_) {
    return false;
  }
}

bool _isCenter(int s) => const {27, 28, 35, 36}.contains(s);
bool _isWideCenter(int s) {
  final f = fileOf(s), r = rankOf(s);
  return f >= 2 && f <= 5 && r >= 2 && r <= 5;
}

int _homeMinors(ChessPosition p, PieceColor c) {
  final rank = c == PieceColor.white ? 0 : 7;
  var n = 0;
  for (final f in [1, 2, 5, 6]) {
    final pc = p.pieceAt(squareOf(f, rank));
    if (pc != null && pc.color == c && (pc.type == PieceType.knight || pc.type == PieceType.bishop)) n++;
  }
  return n;
}

int _clampScore(int s) => s.clamp(-2500, 2500);
bool _isMate(int s) => s.abs() > _mateBound;
int _mateIn(int s) => (ChessEngine.mateScore - s.abs() + 1) ~/ 2;

String evalText(int cp) {
  if (_isMate(cp)) return cp > 0 ? tx('Matt in ${_mateIn(cp)}', 'mate in ${_mateIn(cp)}') : tx('Matt gegen dich', 'mate against you');
  final v = decimalText((cp / 100).toStringAsFixed(1));
  return ltr(cp >= 0 ? '+$v' : v);
}

String _pawns(int cp) {
  final v = (cp.abs() / 100);
  final t = v >= 1.95 ? v.round().toString() : decimalText(v.toStringAsFixed(1));
  final one = t == '1' || t == decimalText('1.0');
  return tx(one ? 'einen Bauern' : '$t Bauern', one ? 'one pawn' : '$t pawns');
}

/// Bewertung in Worten (Sicht des Spielers). Die Zahl der Engine misst den
/// Vorteil in „Bauern“: +1 heißt, du stehst so gut, als hättest du einen
/// Bauern mehr.
/// Gewinnchance in Prozent (0–100) aus Sicht der Seite mit Bewertung [cp].
/// Übliche Faustformel großer Schachseiten: ±100 ≈ 59 %, ±300 ≈ 75 %.
int winChance(int cp) {
  if (_isMate(cp)) return cp > 0 ? 100 : 0;
  final c = _clampScore(cp);
  final w = 50 + 50 * (2 / (1 + exp(-0.00368208 * c)) - 1);
  return w.round().clamp(0, 100);
}

/// Gewinnchance in Worten, z. B. „Deine Gewinnchance: etwa 75 %.“
String winChanceWords(int cp) {
  final w = winChance(cp);
  if (_isMate(cp)) {
    return cp > 0
        ? tx('Du kannst forciert gewinnen.', 'You have a forced win.')
        : tx('Ich kann forciert gewinnen.', 'I have a forced win.');
  }
  return tx('Deine Gewinnchance: etwa $w %.', 'Your winning chance: about $w%.');
}

String evalWords(int cp) {
  if (_isMate(cp)) {
    return cp > 0
        ? tx('du kannst in ${_mateIn(cp)} Zügen mattsetzen', 'you can mate in ${_mateIn(cp)} moves')
        : tx('ich kann dich in ${_mateIn(cp)} Zügen mattsetzen', 'I can mate you in ${_mateIn(cp)} moves');
  }
  if (cp.abs() < 30) return tx('die Stellung ist ausgeglichen', 'the position is equal');
  final who = cp > 0;
  if (cp.abs() < 100) return who ? tx('du stehst leicht besser', 'you are slightly better') : tx('ich stehe leicht besser', 'I am slightly better');
  if (cp.abs() < 300) {
    return who
        ? tx('du stehst klar besser – so, als hättest du ${_pawns(cp)} mehr', 'you are clearly better – as if you had ${_pawns(cp)} more')
        : tx('ich stehe klar besser – so, als hätte ich ${_pawns(cp)} mehr', 'I am clearly better – as if I had ${_pawns(cp)} more');
  }
  final like = cp.abs() >= 750
      ? tx('so viel wie eine Dame', 'as much as a queen')
      : cp.abs() >= 450
          ? tx('so viel wie ein Turm', 'as much as a rook')
          : tx('so viel wie ein Springer oder Läufer', 'as much as a knight or bishop');
  return who
      ? tx('du hast einen großen Vorteil: etwa ${_pawns(cp)}, $like', 'you have a big advantage: about ${_pawns(cp)}, $like')
      : tx('ich habe einen großen Vorteil: etwa ${_pawns(cp)}, $like', 'I have a big advantage: about ${_pawns(cp)}, $like');
}

/// Was die Einordnung (Symbol am Feld) bedeutet.
String qualityMeaning(MoveQuality q) => switch (q) {
      MoveQuality.best => tx('Stern = bester Zug: genau der Zug, den die Engine auch wählt.',
          'Star = best move: exactly what the engine would play.'),
      MoveQuality.good => tx('Daumen = guter Zug: fast so stark wie der beste, du verlierst kaum etwas.',
          'Thumb = good move: nearly as strong as the best, you lose almost nothing.'),
      MoveQuality.inaccuracy => tx('Ausrufezeichen = Ungenauigkeit: spielbar, aber du verschenkst etwas Vorteil (weniger als einen Bauern).',
          'Exclamation = inaccuracy: playable, but you give away a little (less than a pawn).'),
      MoveQuality.mistake => tx('Fragezeichen = Fehler: du verlierst etwa einen bis zwei Bauern an Wert.',
          'Question mark = mistake: you lose about one to two pawns of value.'),
      MoveQuality.blunder => tx('Kreuz = grober Fehler: du verlierst viel, meist eine Figur oder sogar die Partie.',
          'Cross = blunder: you lose a lot, usually a piece or even the game.'),
    };

/// Was ein Zug konkret tut, aus Sicht des Ziehenden („du“ oder „ich“).
List<String> moveFeatures(ChessPosition before, ChessMove m, {required bool me}) {
  final after = before.after(m);
  final piece = before.pieceAt(m.from)!;
  final out = <String>[];
  String own(PieceType t, {bool acc = false}) => me ? myP(t, acc: acc) : yourP(t, acc: acc);
  String their(PieceType t, {bool acc = false}) => me ? yourP(t, acc: acc) : myP(t, acc: acc);
  if (after.isCheckmate) {
    out.add(tx(me ? 'Das ist Schachmatt.' : 'Damit setzt du mich matt.', me ? 'That is checkmate.' : 'That checkmates me.'));
    return out;
  }
  final cap = m.captured;
  if (cap != null) {
    out.add(me
        ? tx('Ich schlage ${their(cap.type, acc: true)} auf ${sq(m.to)}.', 'I capture ${their(cap.type)} on ${sq(m.to)}.')
        : tx('Du schlägst ${their(cap.type, acc: true)} auf ${sq(m.to)}.', 'You capture ${their(cap.type)} on ${sq(m.to)}.'));
  }
  if (m.promotion != null) {
    out.add(tx('Der Bauer wird zur ${_noun(m.promotion!)}.', 'The pawn promotes to a ${_noun(m.promotion!)}.'));
  }
  if (m.isCastling) {
    out.add(me
        ? tx('Ich bringe meinen König mit der Rochade in Sicherheit und hole den Turm ins Spiel.',
            'I castle to keep my king safe and bring my rook into play.')
        : tx('Mit der Rochade bringst du deinen König in Sicherheit und aktivierst den Turm.',
            'Castling keeps your king safe and activates your rook.'));
  }
  final targets = _targetsOf(after, m.to)
      .where((t) => after.pieceAt(t)?.color != piece.color)
      .toList();
  final oppKing = after.kingSquare(piece.color.opposite);
  final kingHit = oppKing != null && after.isInCheck(piece.color.opposite) && _pseudoHitsKing(after, m.to, oppKing);
  final others = targets;
  if (after.isInCheck(after.sideToMove) && !after.isCheckmate) {
    out.add(me ? tx('Ich gebe Schach.', 'I give check.') : tx('Du gibst Schach.', 'You give check.'));
  }
  if (others.length + (kingHit ? 1 : 0) >= 2) {
    final names = others.map((t) => '${their(after.pieceAt(t)!.type, acc: true)} (${sq(t)})').toList();
    if (kingHit) names.insert(0, me ? tx('deinen König', 'your king') : tx('meinen König', 'my king'));
    out.add(me
        ? tx('${_cap(own(piece.type))} greift jetzt ${names.join(' und ')} gleichzeitig an – eine Gabel!',
            '${_cap(own(piece.type))} now attacks ${names.join(' and ')} at once – a fork!')
        : tx('${_cap(own(piece.type))} greift ${names.join(' und ')} gleichzeitig an – eine Gabel!',
            '${_cap(own(piece.type))} attacks ${names.join(' and ')} at once – a fork!'));
  } else if (others.isNotEmpty && cap == null) {
    final t = after.pieceAt(others.first)!.type;
    if (pieceValue(t) > pieceValue(piece.type) || !after.isAttacked(others.first, after.pieceAt(others.first)!.color)) {
      out.add(me
          ? tx('Mit diesem Zug greife ich ${their(t, acc: true)} auf ${sq(others.first)} an.',
              'With this move I attack ${their(t)} on ${sq(others.first)}.')
          : tx('Du greifst ${their(t, acc: true)} auf ${sq(others.first)} an.',
              'You attack ${their(t)} on ${sq(others.first)}.'));
    }
  }
  final opening = before.fullmoveNumber <= 12;
  if (opening && cap == null && !m.isCastling) {
    final home = piece.color == PieceColor.white ? 0 : 7;
    if ((piece.type == PieceType.knight || piece.type == PieceType.bishop) && rankOf(m.from) == home) {
      out.add(me
          ? tx('Ich entwickle ${own(piece.type, acc: true)}${_isWideCenter(m.to) ? ' Richtung Zentrum, dort kontrolliert er mehr Felder' : ''}.',
              'I develop ${own(piece.type)}${_isWideCenter(m.to) ? ' towards the centre where it controls more squares' : ''}.')
          : tx('Du entwickelst ${own(piece.type, acc: true)}${_isWideCenter(m.to) ? ' Richtung Zentrum – dort kontrolliert er mehr Felder' : ''}.',
              'You develop ${own(piece.type)}${_isWideCenter(m.to) ? ' towards the centre where it controls more squares' : ''}.'));
    } else if (piece.type == PieceType.pawn && _isCenter(m.to)) {
      out.add(me
          ? tx('Ich besetze das Zentrum mit einem Bauern.', 'I occupy the centre with a pawn.')
          : tx('Du besetzt das Zentrum mit einem Bauern und gibst deinen Figuren Platz.',
              'You occupy the centre with a pawn and make room for your pieces.'));
    }
  }
  return out;
}

/// Bewertet den Zug des Spielers.
///
/// [best] = beste Engine-Antwort in der Stellung VOR dem Zug (Sicht Spieler),
/// [reply] = beste Antwort des Trainers NACH dem Zug (Sicht Trainer).
CoachFeedback reviewMove({
  required ChessPosition before,
  required ChessMove played,
  required EngineResult? best,
  required EngineResult? reply,
  required int studentElo,
  required bool friendly,
  int seed = 0,
}) {
  final rnd = Random(seed);
  String pick(List<String> l) => l[rnd.nextInt(l.length)];
  final after = before.after(played);
  final me = before.sideToMove;
  final beginner = studentElo <= 800;
  final points = <CoachPoint>[];
  final weak = <Weakness>{};

  final bestBefore = best?.score;
  final evalAfter = reply == null ? null : -reply.score;
  var loss = 0;
  if (bestBefore != null && evalAfter != null && best!.move != played) {
    loss = max(0, _clampScore(bestBefore) - _clampScore(evalAfter));
  }
  final quality = loss <= 25
      ? (best?.move == played ? MoveQuality.best : MoveQuality.good)
      : loss <= 80
          ? MoveQuality.inaccuracy
          : loss <= 200
              ? MoveQuality.mistake
              : MoveQuality.blunder;

  // 1) Was tut der Zug?
  final feats = moveFeatures(before, played, me: false);

  // 2) Gefahren nach dem Zug.
  final dangers = <CoachPoint>[];
  if (reply != null && _isMate(reply.score) && reply.score > 0) {
    dangers.add(CoachPoint(CoachTone.bad, tx('Gefahr', 'Danger'),
        tx('Jetzt kann ich dich in ${_mateIn(reply.score)} Zügen mattsetzen – erster Zug: ${moveText(after, reply.move)}.',
            'Now I can mate you in ${_mateIn(reply.score)} – starting with ${moveText(after, reply.move)}.')));
    weak.add(Weakness.kingSafety);
  } else if (reply != null && quality.index >= MoveQuality.mistake.index) {
    final cap = reply.move.captured;
    if (cap != null && pieceValue(cap.type) >= 1) {
      dangers.add(CoachPoint(CoachTone.bad, tx('Gefahr', 'Danger'),
          tx('Ich kann jetzt ${yourP(cap.type, acc: true)} auf ${sq(reply.move.to)} schlagen (${moveText(after, reply.move)}).'
              '${beginner ? ' ${_cap(yourP(cap.type))} ist etwa ${pieceValue(cap.type)} Bauern wert.' : ''}',
              'I can now capture ${yourP(cap.type)} on ${sq(reply.move.to)} (${moveText(after, reply.move)}).'
              '${beginner ? ' ${_cap(yourP(cap.type))} is worth about ${pieceValue(cap.type)} pawns.' : ''}')));
      weak.add(Weakness.hangingPiece);
    } else {
      final f = moveFeatures(after, reply.move, me: true);
      dangers.add(CoachPoint(CoachTone.bad, tx('Gefahr', 'Danger'),
          tx('Meine starke Antwort wäre ${moveText(after, reply.move)}.${f.isEmpty ? '' : ' ${f.first}'}',
              'My strong reply would be ${moveText(after, reply.move)}.${f.isEmpty ? '' : ' ${f.first}'}')));
    }
  }
  // Nicht mehr gedeckte Figur (z. B. „einzige Deckung der Dame“).
  final looseAfter = loosePieces(after, me);
  final looseBefore = {for (final l in loosePieces(before, me)) l.square};
  for (final l in looseAfter) {
    if (l.square == played.to || looseBefore.contains(l.square)) continue;
    if (before.isAttacked(l.square, me) && !after.isAttacked(l.square, me)) {
      dangers.add(CoachPoint(CoachTone.warn, tx('Deckung', 'Protection'),
          tx('${_cap(yourP(before.pieceAt(played.from)!.type))} hat vorher ${yourP(l.piece.type, acc: true)} auf ${sq(l.square)} gedeckt. Nach dem Zug ist sie/er ungeschützt.'
                  .replaceAll('sie/er', l.piece.type == PieceType.queen ? 'sie' : 'er'),
              '${_cap(yourP(before.pieceAt(played.from)!.type))} was defending ${yourP(l.piece.type)} on ${sq(l.square)}. Now it is unprotected.')));
      weak.add(Weakness.hangingPiece);
      break;
    }
  }
  // Gerettete Figur = gute Verteidigung.
  final defended = looseBefore.isNotEmpty &&
      loosePieces(after, me).where((l) => pieceValue(l.piece.type) >= 3).isEmpty &&
      quality.index <= MoveQuality.good.index;

  // 3) Strategische Hinweise (Eröffnung).
  final strategy = <CoachPoint>[];
  final mover = before.pieceAt(played.from)!;
  if (before.fullmoveNumber <= 8 && mover.type == PieceType.queen && _homeMinors(before, me) >= 3) {
    strategy.add(CoachPoint(CoachTone.warn, tx('Strategie', 'Strategy'),
        tx('Du entwickelst deine Dame sehr früh. Bring zuerst Springer und Läufer ins Spiel – sonst kann ich deine Dame mit Tempo jagen.',
            'You bring your queen out very early. Develop knights and bishops first, or I can chase your queen with tempo.')));
    weak.add(Weakness.earlyQueen);
  }
  if (before.fullmoveNumber <= 12 && mover.type == PieceType.king && !played.isCastling) {
    strategy.add(CoachPoint(CoachTone.warn, tx('Königssicherheit', 'King safety'),
        tx('Dein König zieht, ohne zu rochieren. Damit verlierst du das Rochaderecht, und er bleibt in der Mitte angreifbar.',
            'Your king moves without castling. You lose the right to castle and it stays exposed in the centre.')));
    weak.add(Weakness.kingSafety);
  }
  if (before.fullmoveNumber <= 10 && mover.type == PieceType.pawn && fileOf(played.from) == 5 &&
      before.kingSquare(me) != null && fileOf(before.kingSquare(me)!) == 4) {
    strategy.add(CoachPoint(CoachTone.warn, tx('Königssicherheit', 'King safety'),
        tx('Der f-Bauer schützt deinen König. Wenn er früh zieht, öffnet sich die Diagonale zu deinem König.',
            'The f-pawn shields your king. Moving it early opens the diagonal towards your king.')));
    weak.add(Weakness.kingSafety);
  }
  if (mover.type == PieceType.knight && (fileOf(played.to) == 0 || fileOf(played.to) == 7) && before.fullmoveNumber <= 15 && played.captured == null) {
    strategy.add(CoachPoint(CoachTone.info, tx('Strategie', 'Strategy'),
        tx('Ein Springer am Rand kontrolliert nur wenige Felder. Im Zentrum ist er meist stärker.',
            'A knight on the rim controls few squares. In the centre it is usually stronger.')));
  }
  if (mover.type == PieceType.pawn && played.captured != null) {
    final file = fileOf(played.to);
    var count = 0;
    for (var r = 0; r < 8; r++) {
      final pc = after.pieceAt(squareOf(file, r));
      if (pc != null && pc.color == me && pc.type == PieceType.pawn) count++;
    }
    if (count >= 2 && quality.index >= MoveQuality.inaccuracy.index) {
      strategy.add(CoachPoint(CoachTone.info, tx('Bauernstruktur', 'Pawn structure'),
          tx('Du bekommst einen Doppelbauern auf der ${String.fromCharCode(97 + file)}-Linie. Doppelbauern sind schwerer zu verteidigen.',
              'You now have doubled pawns on the ${String.fromCharCode(97 + file)}-file. Doubled pawns are harder to defend.')));
      weak.add(Weakness.pawnStructure);
    }
  }

  // 4) Bessere Alternative / verpasste Chance.
  CoachPoint? better;
  CoachPoint? teaser;
  if (best != null && best.move != played && quality.index >= MoveQuality.inaccuracy.index) {
    final bf = moveFeatures(before, best.move, me: false);
    final bt = moveText(before, best.move);
    if (_isMate(best.score) && best.score > 0) {
      better = CoachPoint(CoachTone.info, tx('Verpasste Chance', 'Missed chance'),
          tx('Du hattest ein Matt in ${_mateIn(best.score)}! Es beginnt mit $bt. Suche immer zuerst nach Schachgeboten.',
              'You had mate in ${_mateIn(best.score)}! It starts with $bt. Always look for checks first.'));
      teaser = CoachPoint(CoachTone.info, tx('Verpasste Chance', 'Missed chance'),
          tx('Hier hattest du ein Matt in ${_mateIn(best.score)}! Willst du es selbst finden? Tipp: Suche zuerst nach Schachgeboten.',
              'You had mate in ${_mateIn(best.score)} here! Want to find it yourself? Tip: look for checks first.'));
      weak.add(Weakness.missedCheck);
    } else {
      final why = bf.isEmpty ? '' : ' ${bf.join(' ')}';
      better = CoachPoint(CoachTone.info, tx('Besser', 'Better'),
          tx('Stärker war $bt.$why', 'Stronger was $bt.$why'));
      if (best.move.captured != null || bf.any((f) => f.contains('Gabel') || f.contains('fork'))) {
        weak.add(Weakness.missedTactic);
      }
    }
  }
  final endgame = _material(before) <= 26;
  if (endgame && quality.index >= MoveQuality.mistake.index) weak.add(Weakness.endgame);

  // Überschrift: klare Einordnung wie bei einer Partieanalyse.
  final String headline;
  final CoachTone tone;
  final bestText = best != null && best.move != played ? moveText(before, best.move) : null;
  switch (quality) {
    case MoveQuality.best:
      tone = CoachTone.good;
      headline = defended
          ? tx('Bester Zug! Du hast meine Drohung erkannt und richtig reagiert.', 'Best move! You spotted my threat and reacted correctly.')
          : pick([
              tx('Bester Zug! Genau das hätte ich auch gespielt.', 'Best move! Exactly what I would have played.'),
              tx('Bester Zug – stark gesehen!', 'Best move – well spotted!'),
              tx('Perfekt, das ist der beste Zug in dieser Stellung.', 'Perfect, that is the best move in this position.'),
            ]);
    case MoveQuality.good:
      tone = CoachTone.good;
      headline = defended
          ? tx('Guter Zug! Du hast meine Drohung rechtzeitig abgewehrt.', 'Good move! You parried my threat in time.')
          : pick([
              tx('Guter Zug.', 'Good move.'),
              tx('Gut gespielt, das passt.', 'Well played, that works.'),
              tx('Ein solider, guter Zug.', 'A solid, good move.'),
            ]);
    case MoveQuality.inaccuracy:
      tone = CoachTone.info;
      headline = bestText == null
          ? tx('Ungenauigkeit.', 'Inaccuracy.')
          : tx('Ungenauigkeit – es gab einen etwas besseren Zug.', 'Inaccuracy – there was a slightly better move.');
    case MoveQuality.mistake:
      tone = CoachTone.warn;
      headline = bestText == null
          ? tx('Das war ein Fehler.', 'That was a mistake.')
          : tx('Das war ein Fehler! Es gab einen besseren Zug – findest du ihn selbst?', 'That was a mistake! There was a better move – can you find it yourself?');
    case MoveQuality.blunder:
      tone = CoachTone.bad;
      headline = bestText == null
          ? tx('Grober Fehler! Überdenke deinen Zug.', 'Blunder! Rethink your move.')
          : tx('Grober Fehler! Überdenke deinen Zug – es gibt etwas viel Besseres.', 'Blunder! Rethink your move – there is something much better.');
  }

  if (quality.index <= MoveQuality.good.index && feats.isNotEmpty) {
    points.add(CoachPoint(CoachTone.good, tx('Warum gut', 'Why good'), feats.take(2).join(' ')));
  } else if (feats.isNotEmpty && quality.index >= MoveQuality.mistake.index) {
    points.add(CoachPoint(CoachTone.info, tx('Dein Zug', 'Your move'), feats.first));
  }
  final err = classifyError(before: before, played: played, best: best, reply: reply, quality: quality);
  if (err != null && err.kind != ErrorKind.positional || err != null && quality.index >= MoveQuality.mistake.index) {
    points.insert(0, CoachPoint(quality.index >= MoveQuality.mistake.index ? CoachTone.bad : CoachTone.warn,
        tx('Fehlerart: ${err.kind.label}', 'Error type: ${err.kind.label}'), err.kind.explain));
  }
  points.addAll(dangers.take(2));
  if (teaser != null) points.add(teaser);
  points.addAll(strategy.take(1));
  if (evalAfter != null) {
    final lossText = loss >= 40 && !_isMate(bestBefore ?? 0)
        ? tx(' Dein Zug hat dich etwa ${_pawns(loss)} an Wert gekostet.', ' Your move cost you about ${_pawns(loss)} of value.')
        : '';
    points.add(CoachPoint(CoachTone.info, tx('Bewertung', 'Evaluation'),
        '${_cap(evalWords(evalAfter))} (${evalText(evalAfter)}).$lossText'));
    final chanceBefore = bestBefore == null ? null : winChance(bestBefore);
    final chanceAfter = winChance(evalAfter);
    final drop = chanceBefore == null ? 0 : chanceBefore - chanceAfter;
    points.add(CoachPoint(CoachTone.info, tx('Gewinnchance', 'Winning chance'),
        drop >= 5 && !_isMate(evalAfter)
            ? tx('Vor deinem Zug etwa $chanceBefore %, jetzt etwa $chanceAfter %. So viel Siegchance hat der Zug gekostet.',
                'Before your move about $chanceBefore%, now about $chanceAfter%. That is how much winning chance the move cost.')
            : winChanceWords(evalAfter)));
  }
  final showThreat = reply != null && quality.index >= MoveQuality.mistake.index;
  if (best != null && best.move != played && quality.index >= MoveQuality.inaccuracy.index) {
    points.add(CoachPoint(CoachTone.info, tx('Pfeile', 'Arrows'),
        showThreat
            ? tx('Der rote Pfeil zeigt meine gefährliche Antwort. Den besseren Zug verrate ich dir erst, wenn du auf „Besseren Zug zeigen“ tippst – versuch es zuerst selbst!',
                'The red arrow shows my dangerous reply. I only reveal the better move when you tap “Show better move” – try it yourself first!')
            : tx('Den besseren Zug zeige ich dir nur, wenn du auf „Besseren Zug zeigen“ tippst.',
                'I only show the better move when you tap “Show better move”.')));
  }
  points.add(CoachPoint(CoachTone.info, tx('Was heißt das?', 'What does it mean?'), qualityMeaning(quality)));

  // Ermutigung, Überraschungs-Lob und ein Merksatz – abhängig vom
  // bisherigen Verlauf der Partie.
  final tactic = played.captured != null && pieceValue(played.captured!.type) >= 3 ||
      after.isCheckmate ||
      feats.any((f) => f.contains('Gabel') || f.contains('fork'));
  final mood = CoachSession.react(
    seed: seed,
    quality: quality,
    evalAfter: evalAfter,
    tactic: tactic,
    friendly: friendly,
    rnd: rnd,
  );
  if (mood != null) points.insert(0, mood);
  final lesson = CoachSession.lesson(
    seed: seed,
    hanging: weak.contains(Weakness.hangingPiece),
    missedMate: weak.contains(Weakness.missedCheck),
    kingSafety: weak.contains(Weakness.kingSafety),
    earlyQueen: weak.contains(Weakness.earlyQueen),
    opening: before.fullmoveNumber <= 10,
    capture: played.captured != null,
    endgame: endgame,
    good: quality.index <= MoveQuality.good.index,
  );
  points.insert(min(points.length, mood == null ? 2 : 3), lesson);
  final open = CoachSession.openingNote(after, me: false);
  if (open != null) points.insert(min(points.length, 1), open);
  final basics = studentElo <= 500 ? CoachSession.pieceBasics(seed, mover.type) : null;
  if (basics != null) points.insert(min(points.length, 2), basics);
  CoachSession.record(seed, quality, evalAfter, weak: weak);

  return CoachFeedback(
    headline: headline,
    tone: tone,
    quality: quality,
    points: points,
    weaknesses: weak,
    offerCorrection: quality == MoveQuality.blunder,
    hiddenBetter: better,
    better: best?.move,
    threat: showThreat ? reply.move : null,
    evalAfter: evalAfter,
    kind: err?.kind,
    dangerSquare: err?.square,
  );
}

int _material(ChessPosition p) {
  var m = 0;
  for (var s = 0; s < 64; s++) {
    final pc = p.pieceAt(s);
    if (pc != null && pc.type != PieceType.pawn) m += pieceValue(pc.type);
  }
  return m;
}

/// Erklärung des eigenen Trainerzugs (null = nichts Erwähnenswertes).
String? explainOwnMove(ChessPosition before, ChessMove m) {
  final f = moveFeatures(before, m, me: true);
  final open = CoachSession.openingNote(before.after(m), me: true);
  final parts = [...f.take(2), if (open != null) open.text];
  if (parts.isEmpty) return null;
  return parts.join(' ');
}

/// Gestufter Hinweis für die Stellung [p] mit bestem Zug [best].
CoachHint hintFor(ChessPosition p, EngineResult best, int stage) {
  final m = best.move;
  final piece = p.pieceAt(m.from)!;
  final feats = moveFeatures(p, m, me: false);
  final mt = moveText(p, m);
  switch (stage) {
    case 1:
      final String text;
      if (_isMate(best.score) && best.score > 0) {
        text = tx('Hier gibt es ein Matt! Schau dir alle Schachgebote an.', 'There is a mate here! Look at every check.');
      } else {
        final mine = loosePieces(p, p.sideToMove);
        if (mine.isNotEmpty && pieceValue(mine.first.piece.type) >= 3 && m.from == mine.first.square) {
          text = tx('Achtung: ${yourP(mine.first.piece.type)} auf ${sq(mine.first.square)} ist bedroht.',
              'Careful: ${yourP(mine.first.piece.type)} on ${sq(mine.first.square)} is under attack.');
        } else if (m.captured != null) {
          text = tx('Eine meiner Figuren ist nicht gut genug geschützt. Was kannst du schlagen?',
              'One of my pieces is not protected well enough. What can you capture?');
        } else if (feats.any((f) => f.contains('Gabel') || f.contains('fork'))) {
          text = tx('Kannst du zwei meiner Figuren gleichzeitig angreifen?', 'Can you attack two of my pieces at once?');
        } else if (p.after(m).isInCheck(p.sideToMove.opposite)) {
          text = tx('Schau dir meinen König an.', 'Take a look at my king.');
        } else if (mine.isNotEmpty) {
          text = tx('Achtung: ${yourP(mine.first.piece.type)} auf ${sq(mine.first.square)} ist in Gefahr.',
              'Careful: ${yourP(mine.first.piece.type)} on ${sq(mine.first.square)} is in danger.');
        } else {
          text = tx('Welche deiner Figuren steht am schlechtesten? Verbessere sie oder kontrolliere das Zentrum.',
              'Which of your pieces is worst placed? Improve it or control the centre.');
        }
      }
      return CoachHint(1, text);
    case 2:
      return CoachHint(2,
          tx('Schau dir ${yourP(piece.type, acc: true)} auf ${sq(m.from)} an. Mit dieser Figur geht etwas.',
              'Look at ${yourP(piece.type)} on ${sq(m.from)}. Something is possible with it.'),
          mark: m.from);
    case 3:
      return CoachHint(3,
          tx('Probier $mt.${feats.isEmpty ? '' : ' ${feats.first}'}', 'Try $mt.${feats.isEmpty ? '' : ' ${feats.first}'}'),
          mark: m.from,
          arrow: m);
    default:
      final after = p.after(m);
      return CoachHint(4,
          tx('Lösung: $mt. ${feats.join(' ')} Danach gilt: ${evalWords(best.score)}.${after.isCheckmate ? '' : ''}',
              'Solution: $mt. ${feats.join(' ')} Afterwards: ${evalWords(best.score)}.'),
          arrow: m);
  }
}


/// Was der Spieler jetzt tun sollte (ohne gleich die Lösung zu verraten).
/// [lastOpp] = letzter Zug des Trainers.
/// Gibt nur bei wichtigen Momenten etwas zurück (Schach, Matt möglich,
/// Figur bedroht, taktische Chance); allgemeine Tipps höchstens alle paar Züge,
/// damit du selbst denkst. Verrät nie den Zug selbst.
String? adviceFor(ChessPosition p, EngineResult? best, ChessMove? lastOpp, {required int studentElo, bool fewHints = false}) {
  final me = p.sideToMove;
  if (p.isInCheck(me)) {
    return tx('Du stehst im Schach! Du kannst den König wegziehen, eine Figur dazwischenstellen oder die angreifende Figur schlagen.',
        'You are in check! Move the king, block the check or capture the attacker.');
  }
  if (best != null && _isMate(best.score) && best.score > 0) {
    return tx('Hier gibt es ein Matt für dich! Schau dir jedes Schachgebot genau an.',
        'There is a mate for you here! Look closely at every check.');
  }
  final loose = loosePieces(p, me).where((l) => pieceValue(l.piece.type) >= 3).toList();
  if (loose.isNotEmpty) {
    final l = loose.first;
    final att = p.pieceAt(l.attacker.from)!.type;
    return tx('Achtung: ${_cap(myP(att))} greift ${yourP(l.piece.type, acc: true)} auf ${sq(l.square)} an. Bring sie in Sicherheit, decke sie oder greife selbst etwas Wertvolleres an.'
            .replaceAll('Bring sie in Sicherheit, decke sie', l.piece.type == PieceType.queen ? 'Bring sie in Sicherheit, decke sie' : 'Bring ihn in Sicherheit, decke ihn'),
        'Careful: ${myP(att)} attacks ${yourP(l.piece.type)} on ${sq(l.square)}. Move it to safety, defend it or attack something more valuable.');
  }
  // Wenig Hilfe: keine Hinweise auf eigene Chancen – selbst finden.
  if (fewHints) return null;
  if (best != null && best.move.captured != null && pieceValue(best.move.captured!.type) >= 3 &&
      best.score >= 150) {
    return tx('Eine meiner Figuren steht nicht gut geschützt. Findest du sie? Prüfe, was du schlagen kannst.',
        'One of my pieces is not well protected. Can you find it? Check what you can capture.');
  }
  if (best != null) {
    final f = moveFeatures(p, best.move, me: false);
    if (f.any((x) => x.contains('Gabel') || x.contains('fork'))) {
      return tx('Es gibt eine taktische Chance: Kannst du zwei meiner Figuren gleichzeitig angreifen?',
          'There is a tactical chance: can you attack two of my pieces at once?');
    }
  }
  final moveNo = p.fullmoveNumber;
  // Allgemeine Tipps nur jeden dritten Zug.
  if (moveNo % 3 != 1) return null;
  final king = p.kingSquare(me);
  final homeRank = me == PieceColor.white ? 0 : 7;
  final castled = king != null && rankOf(king) == homeRank && (fileOf(king) == 6 || fileOf(king) == 2);
  final canCastle = p.legalMoves.any((m) => m.isCastling);
  if (moveNo <= 3 && _homeMinors(p, me) >= 3) {
    return tx('Eröffnungstipp: Besetze das Zentrum mit einem Bauern (e- oder d-Bauer) und bringe dann Springer und Läufer ins Spiel.',
        'Opening tip: occupy the centre with a pawn (e or d pawn), then bring out knights and bishops.');
  }
  if (moveNo <= 12 && _homeMinors(p, me) >= 2) {
    return undevelopedText(p, me);
  }
  if (!castled && canCastle && moveNo <= 15) {
    return tx('Denk an die Rochade: Sie bringt deinen König in Sicherheit und deinen Turm ins Spiel.',
        'Think about castling: it keeps your king safe and activates your rook.');
  }
  if (lastOpp != null && lastOpp.captured != null) {
    return tx('Ich habe gerade geschlagen. Kannst du zurückschlagen, oder gibt es etwas Besseres?',
        'I just captured. Can you recapture, or is there something better?');
  }
  if (_material(p) <= 26) {
    return tx('Endspiel-Tipp: Hol deinen König ins Spiel und schiebe deine Freibauern nach vorn.',
        'Endgame tip: activate your king and push your passed pawns.');
  }
  return tx('Welche deiner Figuren steht am schlechtesten? Verbessere sie oder suche ein Ziel in meinem Lager.',
      'Which of your pieces is worst placed? Improve it or look for a target in my camp.');
}


/// „Entwickle deine Figuren“ mit genauer Aufzählung je Figurenart und Feld,
/// z. B. „Noch auf dem Startfeld: 1 Springer (g1) und 2 Läufer (c1, f1).“
String undevelopedText(ChessPosition p, PieceColor me) {
  final rank = me == PieceColor.white ? 0 : 7;
  final knights = <String>[];
  final bishops = <String>[];
  for (final f in [1, 2, 5, 6]) {
    final s = squareOf(f, rank);
    final pc = p.pieceAt(s);
    if (pc == null || pc.color != me) continue;
    if (pc.type == PieceType.knight) knights.add(sq(s));
    if (pc.type == PieceType.bishop) bishops.add(sq(s));
  }
  String part(int n, String one, String many, List<String> where) =>
      '$n ${n == 1 ? one : many} (${where.join(', ')})';
  final parts = [
    if (knights.isNotEmpty) part(knights.length, tx('Springer', 'knight'), tx('Springer', 'knights'), knights),
    if (bishops.isNotEmpty) part(bishops.length, tx('Läufer', 'bishop'), tx('Läufer', 'bishops'), bishops),
  ];
  return tx('Entwickle deine Figuren. Noch auf dem Startfeld: ${parts.join(' und ')}.',
      'Develop your pieces. Still on their starting squares: ${parts.join(' and ')}.');
}


/// Verlauf der laufenden Trainingspartie: Serien guter Züge, Fehler,
/// Bewertung – damit der Coach lobt, ermutigt und nicht immer dasselbe sagt.
/// [seed] ist die Zuganzahl nach dem Spielerzug (wächst in einer Partie).
class CoachSession {
  CoachSession._();
  static final Map<int, MoveQuality> _q = {};
  static final Map<int, int> _eval = {};
  static final Set<int> _usedLessons = {};
  static final Map<int, Set<Weakness>> _weak = {};
  static final Set<String> _openingsSaid = {};
  static final Set<PieceType> _basicsSaid = {};

  static void reset() {
    _q.clear();
    _eval.clear();
    _usedLessons.clear();
    _weak.clear();
    _openingsSaid.clear();
    _basicsSaid.clear();
  }

  static Map<String, Opening>? _openingIndex;

  static String _boardKey(ChessPosition p) {
    final f = p.toFen().split(' ');
    return '${f[0]} ${f[1]}';
  }

  /// Bekannte Eröffnung in dieser Stellung (aus der Schachbibliothek).
  static Opening? openingAt(ChessPosition p) {
    _openingIndex ??= () {
      final m = <String, Opening>{};
      for (final o in openings) {
        try {
          m[_boardKey(importGame(o.moves).game.position)] = o;
        } catch (_) {}
      }
      return m;
    }();
    return _openingIndex![_boardKey(p)];
  }

  /// Hinweis „Wir spielen jetzt die … – Idee: …“ (einmal je Eröffnung).
  static CoachPoint? openingNote(ChessPosition after, {required bool me}) {
    final o = openingAt(after);
    if (o == null || !_openingsSaid.add(o.id)) return null;
    return CoachPoint(
        CoachTone.info,
        tx('Eröffnung', 'Opening'),
        tx('Wir sind jetzt in der Eröffnung „${o.name}“. Die Idee: ${o.idea} Mehr dazu findest du in der Schachbibliothek.',
            'We are now in the “${o.name}”. The idea: ${o.idea} You can find more in the chess library.'));
  }

  /// Für Einsteiger: einmal je Figurenart erklären, wie sie zieht.
  static CoachPoint? pieceBasics(int seed, PieceType t) {
    if (seed <= 2) _basicsSaid.clear();
    if (!_basicsSaid.add(t)) return null;
    final (String de, String en) = switch (t) {
      PieceType.pawn => ('Der Bauer zieht ein Feld geradeaus, beim ersten Zug auch zwei. Schlagen kann er nur schräg nach vorn.',
          'The pawn moves one square forward, two on its first move. It captures only diagonally forward.'),
      PieceType.knight => ('Der Springer springt wie ein L: zwei Felder in eine Richtung, dann eins zur Seite. Er kann über andere Figuren springen.',
          'The knight jumps in an L: two squares one way, then one to the side. It can jump over other pieces.'),
      PieceType.bishop => ('Der Läufer zieht schräg, so weit er will. Er bleibt immer auf seiner Feldfarbe.',
          'The bishop moves diagonally as far as it likes. It always stays on its square colour.'),
      PieceType.rook => ('Der Turm zieht gerade – vor, zurück oder zur Seite –, so weit der Weg frei ist.',
          'The rook moves straight – forward, back or sideways – as far as the path is clear.'),
      PieceType.queen => ('Die Dame kann wie Turm und Läufer ziehen: gerade und schräg, beliebig weit. Sie ist deine stärkste Figur.',
          'The queen moves like rook and bishop: straight and diagonal, any distance. She is your strongest piece.'),
      PieceType.king => ('Der König zieht nur ein Feld in jede Richtung. Er darf nie auf ein Feld, das angegriffen wird.',
          'The king moves one square in any direction. It may never move onto an attacked square.'),
    };
    return CoachPoint(CoachTone.info, tx('So zieht die Figur', 'How it moves'), tx(de, en));
  }

  /// Bei neuer Partie oder Zurücknehmen alles ab [seed] vergessen.
  static void _trim(int seed) {
    if (seed <= 2) {
      reset();
      return;
    }
    _q.removeWhere((k, _) => k >= seed);
    _eval.removeWhere((k, _) => k >= seed);
  }

  static void record(int seed, MoveQuality q, int? eval, {Set<Weakness> weak = const {}}) {
    _trim(seed);
    _q[seed] = q;
    if (eval != null) _eval[seed] = eval;
    if (weak.isNotEmpty) _weak[seed] = weak;
  }

  /// Häufigste Schwäche dieser Partie.
  static Weakness? gameWeakness() {
    final c = <Weakness, int>{};
    for (final w in _weak.values.expand((x) => x)) {
      c[w] = (c[w] ?? 0) + 1;
    }
    if (c.isEmpty) return null;
    return (c.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
  }

  static String _weakTip(Weakness w) => switch (w) {
        Weakness.hangingPiece => tx('Prüfe vor jedem Zug, ob deine Figuren gedeckt sind.', 'Check before every move whether your pieces are protected.'),
        Weakness.earlyQueen => tx('Entwickle zuerst Springer und Läufer, dann die Dame.', 'Develop knights and bishops first, then the queen.'),
        Weakness.missedCheck => tx('Suche zuerst nach Schachgeboten und Matt.', 'Look for checks and mates first.'),
        Weakness.kingSafety => tx('Rochiere früh und halte die Bauern vor deinem König.', 'Castle early and keep the pawns in front of your king.'),
        Weakness.pawnStructure => tx('Achte auf deine Bauern – Doppelbauern sind schwer zu verteidigen.', 'Watch your pawns – doubled pawns are hard to defend.'),
        Weakness.missedTactic => tx('Schau nach Gabeln und ungedeckten Figuren des Gegners.', 'Look for forks and undefended enemy pieces.'),
        Weakness.endgame => tx('Im Endspiel: König aktivieren, Freibauern vorschieben.', 'In the endgame: activate the king, push passed pawns.'),
      };

  static List<MoveQuality> _before(int seed) {
    final keys = _q.keys.where((k) => k < seed).toList()..sort();
    return [for (final k in keys) _q[k]!];
  }

  static bool _isGood(MoveQuality q) => q.index <= MoveQuality.good.index;
  static bool _isBad(MoveQuality q) => q.index >= MoveQuality.mistake.index;

  /// Lob, Überraschung oder Mutmacher für diesen Zug (oder null).
  static CoachPoint? react({
    required int seed,
    required MoveQuality quality,
    required int? evalAfter,
    required bool tactic,
    required bool friendly,
    required Random rnd,
  }) {
    if (seed <= 2) reset();
    String pick(List<String> l) => l[rnd.nextInt(l.length)];
    final prev = _before(seed);
    var streak = 0;
    for (final q in prev.reversed) {
      if (!_isGood(q)) break;
      streak++;
    }
    final lastBad = prev.isNotEmpty && _isBad(prev.last);
    final twoBad = prev.length >= 2 && _isBad(prev.last) && _isBad(prev[prev.length - 2]);
    final minEval = _eval.entries.where((e) => e.key < seed).fold<int?>(
        null, (m, e) => m == null || e.value < m ? e.value : m);
    CoachPoint good(String de, String en) => CoachPoint(CoachTone.good, tx('Lob', 'Praise'), tx(de, en));
    CoachPoint cheer(String de, String en) => CoachPoint(CoachTone.good, tx('Kopf hoch', 'Chin up'), tx(de, en));

    if (quality == MoveQuality.best && tactic) {
      return good(
          pick([
            'Wow, den Zug hätte ich nicht von dir erwartet! Genau so spielen starke Spieler.',
            'Das hätte ich dir nicht zugetraut – richtig stark gesehen! Ich bin beeindruckt.',
            'Uff, damit habe ich nicht gerechnet. Du hast die Taktik sofort erkannt!',
          ]),
          pick([
            'Wow, I did not expect that move from you! That is how strong players play.',
            'I did not see that coming – really well spotted! I am impressed.',
            'Oof, I did not expect that. You spotted the tactic right away!',
          ]));
    }
    if (_isGood(quality) && evalAfter != null && minEval != null && minEval <= -200 && evalAfter >= -50) {
      return good('Du hast dich zurückgekämpft! Eben stand ich noch deutlich besser, jetzt ist alles wieder offen. Genau diese Hartnäckigkeit gewinnt Partien.',
          'You fought your way back! A moment ago I was clearly better, now it is open again. That kind of fighting spirit wins games.');
    }
    if (_isGood(quality) && lastBad) {
      return good(
          pick([
            'Stark reagiert! Nach dem Fehler eben hast du dich sofort gefangen.',
            'Sehr gut, du lässt dich von einem Fehler nicht aus der Ruhe bringen.',
          ]),
          pick([
            'Strong reaction! You recovered right after that mistake.',
            'Very good, one mistake does not throw you off.',
          ]));
    }
    if (_isGood(quality) && streak + 1 >= 3 && (streak + 1) % 3 == 0) {
      final n = streak + 1;
      return good('Schon $n gute Züge in Folge! Du spielst richtig konzentriert – weiter so!',
          'Already $n good moves in a row! You are really focused – keep it up!');
    }
    if (quality == MoveQuality.best && rnd.nextInt(4) == 0) {
      return good(
          pick([
            'Den hätte ich so nicht von dir erwartet – sehr gut!',
            'Genau richtig. Du wirst von Zug zu Zug besser.',
            'Klasse! So einen Zug spielt man nicht aus Zufall.',
          ]),
          pick([
            'I did not quite expect that from you – very good!',
            'Exactly right. You get better with every move.',
            'Great! A move like that is no accident.',
          ]));
    }
    if (_isBad(quality) && twoBad) {
      return cheer('Atme kurz durch. Prüfe vor jedem Zug drei Dinge: Gibt es ein Schach? Kann ich etwas schlagen? Was droht mein Gegner? Du schaffst das!',
          'Take a breath. Before every move check three things: is there a check? Can I capture something? What is my opponent threatening? You can do it!');
    }
    if (_isBad(quality)) {
      return cheer(
          friendly
              ? pick([
                  'Kein Problem – genau dafür trainieren wir. Aus Fehlern lernt man am meisten.',
                  'Das passiert jedem, auch Großmeistern. Wichtig ist, dass du verstehst, warum.',
                  'Nicht schlimm! Du kannst den Zug korrigieren und es gleich besser machen.',
                ])
              : pick([
                  'Passiert. Entscheidend ist, was du daraus lernst.',
                  'Ein Fehler, keine Katastrophe. Konzentrier dich auf den nächsten Zug.',
                ]),
          friendly
              ? pick([
                  'No problem – that is exactly what training is for. Mistakes teach the most.',
                  'That happens to everyone, even grandmasters. What matters is understanding why.',
                  'Not a big deal! You can correct the move and do better right away.',
                ])
              : pick([
                  'It happens. What matters is what you learn from it.',
                  'A mistake, not a disaster. Focus on the next move.',
                ]));
    }
    if (quality == MoveQuality.inaccuracy && rnd.nextBool()) {
      return cheer('Du bist auf dem richtigen Weg – es fehlt nur noch ein kleines Stück.',
          'You are on the right track – just a little bit missing.');
    }
    return null;
  }

  static const _general = [
    ('Spiele mit allen Figuren: Eine Figur, die nicht mitspielt, ist wie ein Spieler auf der Bank.', 'Play with all your pieces: an idle piece is like a player on the bench.'),
    ('Wenn du einen guten Zug gefunden hast, suche einen noch besseren.', 'When you find a good move, look for a better one.'),
    ('Türme gehören auf offene Linien – dort, wo keine Bauern im Weg stehen.', 'Rooks belong on open files – where no pawns are in the way.'),
    ('Bauern können nicht zurück. Überlege gut, bevor du sie ziehst.', 'Pawns cannot move back. Think before you push them.'),
    ('Frag dich nach jedem Zug des Gegners: Warum hat er das gespielt? Was will er?', 'After every opponent move ask: why did they play that? What do they want?'),
    ('Tausche, wenn du vorne liegst. Liegst du hinten, halte die Figuren auf dem Brett.', 'Trade when you are ahead. When behind, keep the pieces on the board.'),
    ('Läufer mögen offene Stellungen, Springer mögen geschlossene.', 'Bishops like open positions, knights like closed ones.'),
    ('Ein Springer am Rand ist eine Schande – im Zentrum ist er viel stärker.', 'A knight on the rim is dim – in the centre it is much stronger.'),
    ('Gib nicht ohne Grund Schach. Ein Schach muss dir etwas bringen.', 'Do not give check without a reason. A check should gain you something.'),
    ('Zwei Läufer zusammen sind oft stärker als Läufer und Springer.', 'Two bishops together are often stronger than bishop and knight.'),
  ];

  /// Merksatz passend zur Situation, möglichst ohne Wiederholung.
  static CoachPoint lesson({
    required int seed,
    required bool hanging,
    required bool missedMate,
    required bool kingSafety,
    required bool earlyQueen,
    required bool opening,
    required bool capture,
    required bool endgame,
    required bool good,
  }) {
    if (seed <= 2) _usedLessons.clear();
    (String, String) text;
    if (hanging) {
      text = ('Vor jedem Zug fragen: Welche Figur lasse ich ungedeckt? Was kann mein Gegner danach schlagen?',
          'Before every move ask: which piece do I leave undefended? What can my opponent capture next?');
    } else if (missedMate) {
      text = ('Suche immer zuerst nach Schachgeboten, dann nach Schlagzügen, dann nach Drohungen.',
          'Always look for checks first, then captures, then threats.');
    } else if (kingSafety) {
      text = ('Ein sicherer König ist die halbe Miete. Rochiere früh und lass die Bauern vor dem König stehen.',
          'A safe king is half the battle. Castle early and leave the pawns in front of the king.');
    } else if (earlyQueen) {
      text = ('Die Dame ist deine wertvollste Figur. Bring sie erst ins Spiel, wenn Springer und Läufer entwickelt sind.',
          'The queen is your most valuable piece. Bring her out only after knights and bishops.');
    } else if (capture) {
      text = ('Zähle beim Schlagen: Wie viele Figuren greifen das Feld an, wie viele verteidigen es?',
          'When capturing, count: how many pieces attack the square, how many defend it?');
    } else if (endgame) {
      text = ('Im Endspiel ist der König eine starke Figur – hol ihn ins Zentrum und hilf deinen Bauern.',
          'In the endgame the king is a strong piece – bring it to the centre and help your pawns.');
    } else if (opening && _usedLessons.add(-1)) {
      text = ('Die drei Regeln der Eröffnung: Zentrum besetzen, Figuren entwickeln, König in Sicherheit bringen.',
          'The three opening rules: take the centre, develop your pieces, get your king safe.');
    } else {
      var i = seed % _general.length;
      for (var n = 0; n < _general.length && _usedLessons.contains(i); n++) {
        i = (i + 1) % _general.length;
      }
      _usedLessons.add(i);
      text = _general[i];
    }
    return CoachPoint(CoachTone.info, tx('Merke', 'Remember'), tx(text.$1, text.$2));
  }

  /// Kurze Bilanz der Partie für die Schlussworte des Coaches.
  static String? summary() {
    if (_q.isEmpty) return null;
    final good = _q.values.where(_isGood).length;
    final inacc = _q.values.where((q) => q == MoveQuality.inaccuracy).length;
    final bad = _q.values.where(_isBad).length;
    final total = _q.length;
    final share = (good * 100 / total).round();
    final praise = share >= 70
        ? tx('Das war richtig stark gespielt!', 'That was really strong play!')
        : share >= 45
            ? tx('Da steckt schon viel Gutes drin.', 'There is a lot of good stuff in there already.')
            : tx('Jede Partie macht dich besser – bleib dran!', 'Every game makes you better – keep going!');
    final w = gameWeakness();
    final lessonText = w == null
        ? ''
        : tx(' Daran arbeiten wir als Nächstes: ${w.label}. ${_weakTip(w)}', ' What we work on next: ${w.label}. ${_weakTip(w)}');
    return tx(
        'Deine Bilanz: ${good == 1 ? '1 guter Zug' : '$good gute Züge'}, ${inacc == 1 ? '1 Ungenauigkeit' : '$inacc Ungenauigkeiten'}, $bad Fehler. $praise Ich freue mich auf die nächste Partie mit dir.$lessonText',
        'Your summary: ${good == 1 ? '1 good move' : '$good good moves'}, ${inacc == 1 ? '1 inaccuracy' : '$inacc inaccuracies'}, ${bad == 1 ? '1 mistake' : '$bad mistakes'}. $praise I look forward to our next game.$lessonText');
  }
}

/// Öffentliche Helfer für [coach_insight.dart].
bool isMateScore(int s) => _isMate(s);
int mateInOf(int s) => _mateIn(s);
int clampScore(int s) => _clampScore(s);
int materialOf(ChessPosition p) => _material(p);
