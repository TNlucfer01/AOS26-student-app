// AOS26: one thing the student did in a test that the server doesn't have yet:
// an answer, a Skip, or handing in.

class UnsentAnswer {
  const UnsentAnswer({
    required this.studentId,
    required this.testId,
    required int this.questionId,
    required this.answer,
    required this.timeTakenMs,
    required this.secondsLeft,
  });

  /// Pressed Hand in: goes after the test's answers.
  const UnsentAnswer.handIn({
    required this.studentId,
    required this.testId,
    required this.secondsLeft,
  }) : questionId = null,
       answer = null,
       timeTakenMs = 0;

  const UnsentAnswer._({
    required this.studentId,
    required this.testId,
    required this.questionId,
    required this.answer,
    required this.timeTakenMs,
    required this.secondsLeft,
  });

  /// Brothers and sisters may share the phone.
  final int studentId;
  final int testId;
  final int? questionId;

  /// Null for a Skip.
  final num? answer;
  final int timeTakenMs;

  /// What the test's timer said when it was given (or handed in). The server works out the
  /// time from it, so a wrong clock on the phone changes nothing.
  final int secondsLeft;

  bool get isHandIn => questionId == null;

  factory UnsentAnswer.fromJson(Map<String, dynamic> json) => UnsentAnswer._(
    studentId: json['studentId'] as int,
    testId: json['testId'] as int,
    questionId: json['questionId'] as int?,
    answer: json['answer'] as num?,
    timeTakenMs: json['timeTakenMs'] as int,
    secondsLeft: json['secondsLeft'] as int,
  );

  Map<String, dynamic> toJson() => {
    'studentId': studentId,
    'testId': testId,
    'questionId': questionId,
    'answer': answer,
    'timeTakenMs': timeTakenMs,
    'secondsLeft': secondsLeft,
  };
}
