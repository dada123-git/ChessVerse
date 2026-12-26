/// Schachakademie: Lernpfade, Kurse, Lektionen und Schritte.
library;

import '../../core/l10n/strings.dart';
import '../board/chess_position.dart';

/// Themenbereiche (für Fortschritt und Schwächen).
enum Topic {
  rules('Regeln', 'Rules'),
  mate('Mattbilder', 'Checkmate patterns'),
  opening('Eröffnung', 'Opening'),
  tactics('Taktik', 'Tactics'),
  middlegame('Mittelspiel', 'Middlegame'),
  endgame('Endspiel', 'Endgame');

  const Topic(this._de, this._en);
  final String _de;
  final String _en;
  String get label => tx(_de, _en);
}

/// Ein Schritt einer Lektion.
sealed class LessonStep {
  const LessonStep();
}

/// Erklärung, optional mit Stellung und markiertem Zug.
class InfoStep extends LessonStep {
  const InfoStep(this.title, this.text, {this.fen, this.show});
  final String title;
  final String text;
  final String? fen;

  /// Zug (UCI), der grün markiert wird.
  final String? show;
}

/// Ein Zug in einer Aufgabe: einer der [accept]-Züge oder (bei [mate])
/// jeder Zug, der mattsetzt. Danach optional ein Gegenzug [reply].
class TaskMove {
  const TaskMove(this.accept, {this.mate = false, this.reply});
  const TaskMove.mate() : accept = const [], mate = true, reply = null;
  final List<String> accept;
  final bool mate;
  final String? reply;
}

/// Aufgabe am Brett.
class TaskStep extends LessonStep {
  const TaskStep(
    this.prompt,
    this.fen,
    this.moves, {
    required this.success,
    required this.topic,
    this.hint,
  });
  final String prompt;
  final String fen;
  final List<TaskMove> moves;
  final String success;
  final String? hint;
  final Topic topic;
}

/// Quizfrage mit Antwortmöglichkeiten.
class QuizStep extends LessonStep {
  const QuizStep(
    this.question,
    this.options,
    this.correct, {
    required this.explanation,
    required this.topic,
    this.fen,
  });
  final String question;
  final List<String> options;
  final int correct;
  final String explanation;
  final Topic topic;
  final String? fen;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.topic,
    required this.steps,
  });
  final String id;
  final String title;
  final String summary;
  final Topic topic;
  final List<LessonStep> steps;

  /// Schritte, die bewertet werden (Aufgaben und Quizfragen).
  int get scoredSteps => steps.where((s) => s is! InfoStep).length;
}

class Course {
  const Course({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.lessons,
    required this.exam,
    this.passPercent = 80,
  });
  final String id;
  final String title;
  final String subtitle;
  final List<Lesson> lessons;

  /// Prüfungsaufgaben (ohne Tipps).
  final List<LessonStep> exam;
  final int passPercent;
}

class LearningPath {
  const LearningPath({
    required this.id,
    required this.title,
    required this.description,
    required this.courses,
  });
  final String id;
  final String title;
  final String description;
  final List<Course> courses;
}

/// Ergebnis eines Zugs in einer Aufgabe.
enum TaskResult { correct, done, wrong }

/// Ablauf einer Aufgabe am Brett.
class TaskRun {
  TaskRun(this.task) : position = ChessPosition.fromFen(task.fen);

  final TaskStep task;
  ChessPosition position;

  /// Seite des Spielers: Er macht immer den ersten Zug der Aufgabe.
  late final PieceColor playerSide = ChessPosition.fromFen(task.fen).sideToMove;
  int index = 0;
  int moveCount = 0;
  ChessMove? lastMove;
  bool failed = false;
  bool done = false;

  /// Gegenzug wartet.
  String? pendingReply;

  bool accepts(ChessMove m) {
    if (done || pendingReply != null) return false;
    final tm = task.moves[index];
    if (tm.accept.contains(m.uci)) return true;
    return tm.mate && position.after(m).isCheckmate;
  }

  /// Ein möglicher richtiger Zug (für Tipps und „Lösung zeigen“).
  ChessMove? get expected {
    if (done || pendingReply != null) return null;
    final tm = task.moves[index];
    for (final m in position.legalMoves) {
      if (tm.accept.contains(m.uci)) return m;
    }
    if (tm.mate) {
      for (final m in position.legalMoves) {
        if (position.after(m).isCheckmate) return m;
      }
    }
    return null;
  }

  void _apply(ChessMove m) {
    position = position.after(m);
    lastMove = m;
    moveCount++;
  }

  TaskResult tryMove(ChessMove m) {
    if (!accepts(m)) {
      failed = true;
      return TaskResult.wrong;
    }
    _apply(m);
    final reply = task.moves[index].reply;
    index++;
    if (reply != null) {
      pendingReply = reply;
      return TaskResult.correct;
    }
    if (index >= task.moves.length) {
      done = true;
      return TaskResult.done;
    }
    return TaskResult.correct;
  }

  void playReply() {
    final r = pendingReply;
    if (r == null) return;
    pendingReply = null;
    final m = position.legalMoves.where((x) => x.uci == r).firstOrNull;
    if (m != null) _apply(m);
    if (index >= task.moves.length) done = true;
  }

  /// Spielt den nächsten Lösungszug (zählt als Fehler).
  void showNext() {
    failed = true;
    if (pendingReply != null) {
      playReply();
      return;
    }
    final m = expected;
    if (m == null) {
      done = true;
      return;
    }
    tryMove(m);
    failed = true;
  }
}
