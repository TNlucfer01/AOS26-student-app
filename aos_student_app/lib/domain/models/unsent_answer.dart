// AOS26: one thing the student did in a Sitting that the server doesn't have
// yet: an answer, a Skip, or handing in.

import 'sitting_id.dart';

class UnsentAnswer {
  const UnsentAnswer({
    required this.sitting,
    required int this.questionId,
    required this.answer,
    required this.timeTakenMs,
    required this.secondsLeft,
  });

  /// Pressed Hand in: goes after the Sitting's answers.
  const UnsentAnswer.handIn({required this.sitting, required this.secondsLeft})
    : questionId = null,
      answer = null,
      timeTakenMs = 0;

  const UnsentAnswer._({
    required this.sitting,
    required this.questionId,
    required this.answer,
    required this.timeTakenMs,
    required this.secondsLeft,
  });

  final SittingId sitting;
  final int? questionId;

  /// Null for a Skip.
  final num? answer;
  final int timeTakenMs;

  /// What the timer said when it was given (or handed in). The server works out the
  /// time from it, so a wrong clock on the phone changes nothing.
  final int secondsLeft;

  bool get isHandIn => questionId == null;

  /// `testId` is also a Competition's id. Never rename it: phones have saved it.
  factory UnsentAnswer.fromJson(Map<String, dynamic> json) => UnsentAnswer._(
    sitting: (studentId: json['studentId'] as int, paperId: json['testId'] as int),
    questionId: json['questionId'] as int?,
    answer: json['answer'] as num?,
    timeTakenMs: json['timeTakenMs'] as int,
    secondsLeft: json['secondsLeft'] as int,
  );

  Map<String, dynamic> toJson() => {
    'studentId': sitting.studentId,
    'testId': sitting.paperId,
    'questionId': questionId,
    'answer': answer,
    'timeTakenMs': timeTakenMs,
    'secondsLeft': secondsLeft,
  };
}
