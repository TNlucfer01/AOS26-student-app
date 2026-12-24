// AOS26: a handed-in test question by question. The server decides right,
// wrong or skipped, and sends the right answers only once the test has ended
// for everyone (SD-14).

import 'running_test.dart';
import 'test_marks.dart';
import 'wire.dart';

class TestReview {
  const TestReview({
    required this.marks,
    required this.answersOpen,
    required this.answersExpectedAt,
    required this.questions,
  });

  final TestMarks marks;

  /// The right answers are here.
  final bool answersOpen;

  /// About when they will be, if the server knows.
  final DateTime? answersExpectedAt;
  final List<ReviewedQuestion> questions;

  factory TestReview.fromJson(Map<String, dynamic> json) {
    final answers = json['rightAnswers'] as Map<String, dynamic>;
    final expectedAt = answers['expectedAt'] as String?;
    return TestReview(
      marks: TestMarks.fromJson(json['marks'] as Map<String, dynamic>),
      answersOpen: answers['open'] as bool,
      answersExpectedAt: expectedAt == null ? null : DateTime.parse(expectedAt),
      questions: [
        for (final q in json['questions'] as List)
          ReviewedQuestion.fromJson(q as Map<String, dynamic>),
      ],
    );
  }
}

enum QuestionResult {
  right,
  wrong,
  skipped,

  /// One a newer server sends and this app doesn't know.
  unknown;

  static const _words = {'right': right, 'wrong': wrong, 'skipped': skipped};
  static QuestionResult fromWire(Object? word) => readWord(_words, word, unknown: unknown);
}

class ReviewedQuestion {
  const ReviewedQuestion({
    required this.number,
    required this.type,
    required this.numbers,
    required this.answerGiven,
    required this.result,
    required this.rightAnswer,
  });

  final int number;
  final QuestionType type;
  final List<num> numbers;

  /// Null when skipped.
  final num? answerGiven;
  final QuestionResult result;

  /// Null until the server sends it.
  final num? rightAnswer;

  /// On one line: "45 + 12 − 8", "34 × 7" or "84 ÷ 7".
  String get sum => switch (type) {
    QuestionType.addSub => [
      formatNumber(numbers.first),
      for (final n in numbers.skip(1)) n < 0 ? '− ${formatNumber(-n)}' : '+ ${formatNumber(n)}',
    ].join(' '),
    QuestionType.multiply => numbers.map(formatNumber).join(' × '),
    QuestionType.divide => numbers.map(formatNumber).join(' ÷ '),
    QuestionType.unknown => updateTheApp,
  };

  factory ReviewedQuestion.fromJson(Map<String, dynamic> json) => ReviewedQuestion(
    number: (json['position'] as num).toInt(),
    type: QuestionType.fromWire(json['type']),
    numbers: [for (final n in json['numbers'] as List) n as num],
    answerGiven: json['answerGiven'] as num?,
    result: QuestionResult.fromWire(json['result']),
    rightAnswer: json['rightAnswer'] as num?,
  );
}

/// "49", "0.75" or "−8": a real minus sign, and no ".0".
String formatNumber(num n) => '${n == n.truncate() ? n.truncate() : n}'.replaceFirst('-', '−');
