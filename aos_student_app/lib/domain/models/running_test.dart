// AOS26: a test or an exam the student is inside: the time left and the questions. The
// server never sends the right answers with it.

import 'unsent_answer.dart';
import 'wire.dart';

/// A test the academy sent, or the exam of a Competition. Both work the same,
/// but an exam is ranked: late answers don't count, and marks come later.
enum SittingKind { test, exam }

class RunningTest {
  const RunningTest({required this.level, required this.secondsLeft, required this.questions});

  final int level;

  /// By the server's clock, when it answered.
  final int secondsLeft;
  final List<Question> questions;

  /// With what the student did that the server doesn't know yet.
  RunningTest withUnsent(List<UnsentAnswer> unsent) => RunningTest(
    level: level,
    secondsLeft: secondsLeft,
    questions: [
      for (final q in questions)
        Question(
          id: q.id,
          type: q.type,
          numbers: q.numbers,
          answered: q.answered || unsent.any((u) => u.questionId == q.id && u.answer != null),
          skipped: q.skipped || unsent.any((u) => u.questionId == q.id && u.answer == null),
        ),
    ],
  );

  factory RunningTest.fromJson(Map<String, dynamic> json) {
    final test = json['test'] as Map<String, dynamic>;
    return RunningTest(
      level: (test['level'] as num).toInt(),
      secondsLeft: (test['secondsLeft'] as num).toInt(),
      questions: [
        for (final q in json['questions'] as List) Question.fromJson(q as Map<String, dynamic>),
      ],
    );
  }
}

enum QuestionType {
  addSub,
  multiply,
  divide,

  /// A newer kind of sum. Never draw it as another one.
  unknown;

  static const _words = {'add_sub': addSub, 'multiply': multiply, 'divide': divide};
  static QuestionType fromWire(Object? word) => readWord(_words, word, unknown: unknown);
}

class Question {
  const Question({
    required this.id,
    required this.type,
    required this.numbers,
    required this.answered,
    required this.skipped,
  });

  final int id;
  final QuestionType type;
  final List<num> numbers;
  final bool answered;

  /// Moved past without an answer. It can still be answered.
  final bool skipped;

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    id: (json['id'] as num).toInt(),
    type: QuestionType.fromWire(json['type']),
    numbers: [for (final n in json['numbers'] as List) n as num],
    answered: json['answerGiven'] != null,
    skipped: json['skipped'] as bool,
  );
}
