// AOS26: a test the student is inside: the time left and the questions. The
// server never sends the right answers with it.

class RunningTest {
  const RunningTest({required this.level, required this.secondsLeft, required this.questions});

  final int level;

  /// By the server's clock, when it answered.
  final int secondsLeft;
  final List<Question> questions;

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

enum QuestionType { addSub, multiply, divide }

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
    type: switch (json['type']) {
      'multiply' => QuestionType.multiply,
      'divide' => QuestionType.divide,
      _ => QuestionType.addSub,
    },
    numbers: [for (final n in json['numbers'] as List) n as num],
    answered: json['answerGiven'] != null,
    skipped: json['skipped'] as bool,
  );
}
