/// Trainer-Profile: Name, Charakter, Elo, Spielstil, Spezialgebiet,
/// Art zu sprechen, Stimme und Porträt (eigene Vektor-Zeichnung im
/// einheitlichen ChessRegent-Stil, keine fremden Bilder).
library;

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../puzzles/puzzle_service.dart';
import 'coach_analyst.dart';
import 'coach_service.dart';

/// Spezialgebiet eines Trainers.
enum CoachSpecialty {
  beginners('Einsteiger', 'Beginners', Icons.school_outlined),
  tactics('Taktik', 'Tactics', Icons.bolt),
  strategy('Strategie', 'Strategy', Icons.account_tree_outlined),
  attack('Angriff', 'Attack', Icons.local_fire_department_outlined),
  defence('Verteidigung', 'Defence', Icons.shield_outlined),
  openings('Eröffnungen', 'Openings', Icons.menu_book_outlined),
  endgames('Endspiel', 'Endgames', Icons.flag_outlined);

  const CoachSpecialty(this._de, this._en, this.icon);
  final String _de;
  final String _en;
  final IconData icon;
  String get label => tx(_de, _en);

  /// Passendes Rätsel-Training.
  PuzzleFilter get puzzleFilter => switch (this) {
        beginners => PuzzleFilter.mate1,
        tactics => PuzzleFilter.fork,
        strategy => PuzzleFilter.tactics,
        attack => PuzzleFilter.mate2,
        defence => PuzzleFilter.backRankMate,
        openings => PuzzleFilter.pin,
        endgames => PuzzleFilter.mate3,
      };
}

/// Frisur im Porträt.
enum HairStyle { short, long, bun, bald, curly, side }

/// Aussehen im Porträt (alles eigene Formen, gleicher Stil für alle).
class PortraitLook {
  const PortraitLook({
    required this.skin,
    required this.hair,
    required this.outfit,
    required this.accent,
    required this.hairStyle,
    this.glasses = false,
    this.beard = false,
  });
  final Color skin;
  final Color hair;
  final Color outfit;
  final Color accent;
  final HairStyle hairStyle;
  final bool glasses;
  final bool beard;
}

/// Vollständiges Trainerprofil.
class CoachProfile {
  const CoachProfile({
    required this.persona,
    required this.elo,
    required this.level,
    required this.specialty,
    required this.personalityDe,
    required this.personalityEn,
    required this.playStyleDe,
    required this.playStyleEn,
    required this.speechDe,
    required this.speechEn,
    required this.look,
    required this.pitch,
    required this.rate,
    required this.female,
  });

  final Persona persona;

  /// Spielstärke als Gegner (Elo) und passende Computerstufe.
  final int elo;
  final int level;
  final CoachSpecialty specialty;
  final String personalityDe;
  final String personalityEn;
  final String playStyleDe;
  final String playStyleEn;
  final String speechDe;
  final String speechEn;
  final PortraitLook look;

  /// Stimme: Tonhöhe und Tempo (Sprachausgabe des Browsers).
  final double pitch;
  final double rate;
  final bool female;

  String get name => persona.label;
  String get personality => tx(personalityDe, personalityEn);
  String get playStyle => tx(playStyleDe, playStyleEn);
  String get speech => tx(speechDe, speechEn);

  /// Herausforderung dieses Trainers.
  String get challenge => tx('Besiege ${persona.label} in einer gewerteten Partie.',
      'Beat ${persona.label} in a rated game.');
}

const _skinA = Color(0xFFF1C9A5);
const _skinB = Color(0xFFD9A47E);
const _skinC = Color(0xFFA8714E);
const _skinD = Color(0xFF7A4E33);

/// Alle Trainer.
const kCoachProfiles = <Persona, CoachProfile>{
  Persona.emma: CoachProfile(
    persona: Persona.emma, elo: 100, level: 1, specialty: CoachSpecialty.beginners,
    personalityDe: 'Sanft und sehr geduldig', personalityEn: 'Gentle and very patient',
    playStyleDe: 'Spielt langsam und lässt dir Fehler durchgehen – ideal für die ersten Schritte (100–300 Elo)', playStyleEn: 'Plays slowly and forgives mistakes – ideal for your first steps (100–300 Elo)',
    speechDe: 'Erklärt Figurenzüge, Regeln und erste Gefahren', speechEn: 'Explains how pieces move, rules and first dangers',
    look: PortraitLook(skin: _skinB, hair: Color(0xFFC98B4F), outfit: Color(0xFF6B3F6B), accent: Color(0xFFF2C6D8), hairStyle: HairStyle.long),
    pitch: 1.15, rate: 0.88, female: true,
  ),
  Persona.sophie: CoachProfile(
    persona: Persona.sophie, elo: 500, level: 2, specialty: CoachSpecialty.tactics,
    personalityDe: 'Fröhlich und klar', personalityEn: 'Cheerful and clear',
    playStyleDe: 'Zeigt einfache Taktiken, Eröffnungsideen und Mattbilder (500–700 Elo)', playStyleEn: 'Shows simple tactics, opening ideas and mating patterns (500–700 Elo)',
    speechDe: 'Kurz, freundlich, mit vielen Beispielen', speechEn: 'Short, friendly, with many examples',
    look: PortraitLook(skin: _skinC, hair: Color(0xFF2B1B14), outfit: Color(0xFF2E5A8A), accent: Color(0xFFD4B477), hairStyle: HairStyle.bun),
    pitch: 1.2, rate: 1.0, female: true,
  ),
  Persona.leo: CoachProfile(
    persona: Persona.leo, elo: 300, level: 1, specialty: CoachSpecialty.beginners,
    personalityDe: 'Freundlich und geduldig', personalityEn: 'Friendly and patient',
    playStyleDe: 'Ruhig und sicher: Figurenwerte, einfache Angriffe, Verteidigung (300–500 Elo)', playStyleEn: 'Calm and safe: piece values, simple attacks, defence (300–500 Elo)',
    speechDe: 'Ermutigend, erklärt Schritt für Schritt', speechEn: 'Encouraging, explains step by step',
    look: PortraitLook(skin: _skinA, hair: Color(0xFF8A5A2B), outfit: Color(0xFF2E6B5E), accent: Color(0xFFD4B477), hairStyle: HairStyle.short),
    pitch: 1.0, rate: 0.95, female: false,
  ),
  Persona.vera: CoachProfile(
    persona: Persona.vera, elo: 2100, level: 8, specialty: CoachSpecialty.tactics,
    personalityDe: 'Streng und direkt', personalityEn: 'Strict and direct',
    playStyleDe: 'Scharf und taktisch, bestraft jeden Fehler', playStyleEn: 'Sharp and tactical, punishes every mistake',
    speechDe: 'Kurz, klar, ohne Umwege', speechEn: 'Short, clear, no detours',
    look: PortraitLook(skin: _skinB, hair: Color(0xFF1E1A1A), outfit: Color(0xFF5B1F2A), accent: Color(0xFFD4B477), hairStyle: HairStyle.bun, glasses: true),
    pitch: 1.05, rate: 1.05, female: true,
  ),
  Persona.bruno: CoachProfile(
    persona: Persona.bruno, elo: 2000, level: 7, specialty: CoachSpecialty.strategy,
    personalityDe: 'Witzig und neugierig', personalityEn: 'Funny and curious',
    playStyleDe: 'Positionell, baut langsam Druck auf', playStyleEn: 'Positional, builds pressure slowly',
    speechDe: 'Mit Humor und Geschichten', speechEn: 'With humour and stories',
    look: PortraitLook(skin: _skinA, hair: Color(0xFFBDB7AE), outfit: Color(0xFF3B3F6B), accent: Color(0xFFE3D3AE), hairStyle: HairStyle.bald, glasses: true, beard: true),
    pitch: 0.85, rate: 0.92, female: false,
  ),
  Persona.nika: CoachProfile(
    persona: Persona.nika, elo: 1900, level: 6, specialty: CoachSpecialty.attack,
    personalityDe: 'Energiegeladen und mutig', personalityEn: 'Energetic and bold',
    playStyleDe: 'Greift den König an, opfert gern', playStyleEn: 'Attacks the king, loves sacrifices',
    speechDe: 'Schnell und begeistert', speechEn: 'Fast and enthusiastic',
    look: PortraitLook(skin: _skinC, hair: Color(0xFFB0342B), outfit: Color(0xFF1F3B5B), accent: Color(0xFFF08A4B), hairStyle: HairStyle.long),
    pitch: 1.15, rate: 1.1, female: true,
  ),
  Persona.ole: CoachProfile(
    persona: Persona.ole, elo: 1850, level: 6, specialty: CoachSpecialty.defence,
    personalityDe: 'Gelassen und aufmerksam', personalityEn: 'Relaxed and attentive',
    playStyleDe: 'Verteidigt zäh und wartet auf deinen Fehler', playStyleEn: 'Defends stubbornly and waits for your mistake',
    speechDe: 'Ruhig, mit vielen Warnhinweisen', speechEn: 'Calm, with many warnings',
    look: PortraitLook(skin: _skinB, hair: Color(0xFF4A3426), outfit: Color(0xFF44573A), accent: Color(0xFFB9C7A2), hairStyle: HairStyle.curly, beard: true),
    pitch: 0.9, rate: 0.9, female: false,
  ),
  Persona.amara: CoachProfile(
    persona: Persona.amara, elo: 2050, level: 7, specialty: CoachSpecialty.openings,
    personalityDe: 'Analytisch und genau', personalityEn: 'Analytical and precise',
    playStyleDe: 'Kennt viele Eröffnungen, spielt nach Plan', playStyleEn: 'Knows many openings, plays to a plan',
    speechDe: 'Sachlich, mit Zahlen und Fakten', speechEn: 'Factual, with numbers and facts',
    look: PortraitLook(skin: _skinD, hair: Color(0xFF15110F), outfit: Color(0xFF6B4A1F), accent: Color(0xFFD4B477), hairStyle: HairStyle.curly, glasses: true),
    pitch: 1.0, rate: 1.0, female: true,
  ),
  Persona.henrik: CoachProfile(
    persona: Persona.henrik, elo: 2350, level: 9, specialty: CoachSpecialty.endgames,
    personalityDe: 'Weise und geduldig', personalityEn: 'Wise and patient',
    playStyleDe: 'Tauscht gern ab und gewinnt im Endspiel', playStyleEn: 'Likes to trade down and wins the endgame',
    speechDe: 'Bedächtig, mit alten Schachweisheiten', speechEn: 'Thoughtful, with old chess wisdom',
    look: PortraitLook(skin: _skinA, hair: Color(0xFFE6E2DA), outfit: Color(0xFF2A2A30), accent: Color(0xFFD4B477), hairStyle: HairStyle.side, beard: true),
    pitch: 0.8, rate: 0.85, female: false,
  ),
};

extension CoachInfo on Persona {
  CoachProfile get profile => kCoachProfiles[this]!;

  /// Freundlicher Ton (Einsteiger-Trainer).
  bool get friendly => const {Persona.emma, Persona.leo, Persona.sophie, Persona.ole}.contains(this);
}

/// Anlass für einen Kommentar während der Partie.
enum CoachMoment { start, check, capture, bigCapture, lostPiece, win, loss, draw, hint }

/// Kommentar eines Trainers zu einem Moment (nie ein Zughinweis, außer [hint]).
String coachComment(Persona p, CoachMoment m, {int seed = 0}) {
  if (m == CoachMoment.start) CoachSession.reset();
  final r = Random(seed);
  final sum = CoachSession.summary();
  final tail = sum == null ? '' : ' $sum';
  String pick(List<String> l) => l[r.nextInt(l.length)];
  final c = p.profile;
  final friendly = p.friendly;
  final strict = p == Persona.vera || p == Persona.amara;
  return switch (m) {
    CoachMoment.start => pick([
        tx('Hallo, ich bin ${c.name}. ${c.playStyleDe}. Viel Spaß!',
            'Hi, I am ${c.name}. ${c.playStyleEn}. Have fun!'),
        tx('Auf eine gute Partie! Mein Gebiet: ${c.specialty.label}.',
            'To a good game! My field: ${c.specialty.label}.'),
      ]),
    CoachMoment.check => friendly
        ? tx('Schach! Schau genau, wohin dein König kann.', 'Check! Look carefully where your king can go.')
        : strict
            ? tx('Schach. Wie reagierst du?', 'Check. How do you respond?')
            : tx('Schach! Ich klopfe mal an deine Tür.', 'Check! Knock knock.'),
    CoachMoment.capture => pick([
        tx('Hm, interessanter Tausch.', 'Hm, interesting trade.'),
        tx('Das Brett wird leerer …', 'The board is getting emptier …'),
      ]),
    CoachMoment.bigCapture => friendly
        ? tx('Gut gesehen! Das war eine wertvolle Figur.', 'Well spotted! That was a valuable piece.')
        : strict
            ? tx('Korrekt geschlagen. Ich muss besser aufpassen.', 'Correct capture. I must be more careful.')
            : tx('Autsch! Die hätte ich gern behalten.', 'Ouch! I wanted to keep that one.'),
    CoachMoment.lostPiece => friendly
        ? tx('Kopf hoch, die Partie ist noch lang.', 'Chin up, the game is still long.')
        : strict
            ? tx('Das kostet Material. Konzentration!', 'That costs material. Focus!')
            : tx('Danke für das Geschenk!', 'Thanks for the gift!'),
    CoachMoment.win => tx('Glückwunsch, du hast mich besiegt! Das hast du dir verdient.$tail',
        'Congratulations, you beat me! You earned it.$tail'),
    CoachMoment.loss => friendly
        ? tx('Gute Partie! Schau dir die Analyse an, dort lernst du am meisten.$tail Gib nicht auf – die nächste Partie holst du dir!',
            'Good game! Have a look at the analysis, that is where you learn most.$tail Do not give up – you will get the next one!')
        : tx('Diesmal ich. Die Analyse zeigt dir, wo es kippte.$tail', 'My win this time. The analysis shows where it turned.$tail'),
    CoachMoment.draw => tx('Remis – ein faires Ergebnis.$tail', 'A draw – a fair result.$tail'),
    CoachMoment.hint => tx('Mein Tipp: Schau dir das markierte Feld an.', 'My tip: look at the highlighted square.'),
  };
}

/// Gezeichnetes Porträt eines Trainers.
class CoachAvatar extends StatelessWidget {
  const CoachAvatar(this.persona, {super.key, this.size = 58});
  final Persona persona;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          key: Key('coach_avatar_${persona.name}'),
          painter: _PortraitPainter(persona.profile.look),
        ),
      );
}

class _PortraitPainter extends CustomPainter {
  _PortraitPainter(this.look);
  final PortraitLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final c = Offset(s / 2, s / 2);
    final clip = Path()..addOval(Rect.fromCircle(center: c, radius: s / 2));
    canvas.save();
    canvas.clipPath(clip);
    // Hintergrund: Verlauf in der Akzentfarbe
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(colors: [
          Color.lerp(look.accent, Colors.white, 0.25)!,
          Color.lerp(look.accent, Colors.black, 0.45)!,
        ]).createShader(Offset.zero & size),
    );
    final skin = Paint()..color = look.skin;
    final hair = Paint()..color = look.hair;
    // Haare hinten (lang)
    if (look.hairStyle == HairStyle.long) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(s * 0.24, s * 0.22, s * 0.52, s * 0.62), Radius.circular(s * 0.2)),
          hair);
    }
    // Schultern / Kleidung
    canvas.drawOval(Rect.fromLTWH(s * 0.12, s * 0.74, s * 0.76, s * 0.5), Paint()..color = look.outfit);
    // Kragen-Akzent
    final collar = Path()
      ..moveTo(s * 0.42, s * 0.76)
      ..lineTo(s * 0.5, s * 0.86)
      ..lineTo(s * 0.58, s * 0.76)
      ..close();
    canvas.drawPath(collar, Paint()..color = look.accent);
    // Hals
    canvas.drawRect(Rect.fromLTWH(s * 0.44, s * 0.6, s * 0.12, s * 0.16), skin);
    // Kopf
    final head = Rect.fromLTWH(s * 0.31, s * 0.24, s * 0.38, s * 0.44);
    canvas.drawOval(head, skin);
    // Ohren
    canvas.drawCircle(Offset(s * 0.31, s * 0.47), s * 0.04, skin);
    canvas.drawCircle(Offset(s * 0.69, s * 0.47), s * 0.04, skin);
    // Bart
    if (look.beard) {
      final beard = Path()
        ..moveTo(s * 0.33, s * 0.5)
        ..quadraticBezierTo(s * 0.5, s * 0.78, s * 0.67, s * 0.5)
        ..quadraticBezierTo(s * 0.5, s * 0.62, s * 0.33, s * 0.5)
        ..close();
      canvas.drawPath(beard, hair);
    }
    // Haare oben
    switch (look.hairStyle) {
      case HairStyle.short:
        canvas.drawArc(Rect.fromLTWH(s * 0.3, s * 0.2, s * 0.4, s * 0.3), pi, pi, true, hair);
      case HairStyle.long:
        canvas.drawArc(Rect.fromLTWH(s * 0.29, s * 0.19, s * 0.42, s * 0.32), pi, pi, true, hair);
      case HairStyle.bun:
        canvas.drawArc(Rect.fromLTWH(s * 0.3, s * 0.21, s * 0.4, s * 0.26), pi, pi, true, hair);
        canvas.drawCircle(Offset(s * 0.5, s * 0.18), s * 0.08, hair);
      case HairStyle.bald:
        canvas.drawArc(Rect.fromLTWH(s * 0.29, s * 0.34, s * 0.06, s * 0.14), pi / 2, pi, true, hair);
        canvas.drawArc(Rect.fromLTWH(s * 0.65, s * 0.34, s * 0.06, s * 0.14), -pi / 2, pi, true, hair);
      case HairStyle.curly:
        for (var i = 0; i < 7; i++) {
          final a = pi + i * pi / 6;
          canvas.drawCircle(Offset(s * 0.5 + cos(a) * s * 0.19, s * 0.36 + sin(a) * s * 0.15), s * 0.075, hair);
        }
      case HairStyle.side:
        canvas.drawArc(Rect.fromLTWH(s * 0.3, s * 0.2, s * 0.4, s * 0.28), pi, pi, true, hair);
        canvas.drawRect(Rect.fromLTWH(s * 0.3, s * 0.33, s * 0.05, s * 0.12), hair);
        canvas.drawRect(Rect.fromLTWH(s * 0.65, s * 0.33, s * 0.05, s * 0.12), hair);
    }
    // Augen
    final eye = Paint()..color = const Color(0xFF231C18);
    canvas.drawCircle(Offset(s * 0.43, s * 0.46), s * 0.022, eye);
    canvas.drawCircle(Offset(s * 0.57, s * 0.46), s * 0.022, eye);
    // Brille
    if (look.glasses) {
      final g = Paint()
        ..color = const Color(0xFF2B2522)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.018;
      canvas.drawCircle(Offset(s * 0.43, s * 0.46), s * 0.055, g);
      canvas.drawCircle(Offset(s * 0.57, s * 0.46), s * 0.055, g);
      canvas.drawLine(Offset(s * 0.485, s * 0.46), Offset(s * 0.515, s * 0.46), g);
    }
    // Lächeln
    final mouth = Paint()
      ..color = const Color(0xFF7A3B2E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.018
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromLTWH(s * 0.44, s * 0.5, s * 0.12, s * 0.08), 0.2, pi - 0.4, false, mouth);
    canvas.restore();
    // Goldrand
    canvas.drawCircle(
      c,
      s / 2 - s * 0.02,
      Paint()
        ..color = const Color(0xFFD4B477)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.04,
    );
  }

  @override
  bool shouldRepaint(_PortraitPainter old) => old.look != look;
}
