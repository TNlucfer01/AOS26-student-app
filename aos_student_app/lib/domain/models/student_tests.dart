// AOS26: what Home, the Tests tab and Progress show: the student, the tests to
// take, the finished ones and the Level history, as the server sends them.

import '../../utils/percent.dart';
import 'held_level.dart';
import 'student.dart';

class StudentTests {
  const StudentTests({
    required this.student,
    required this.toTake,
    required this.finished,
    required this.levels,
    required this.limited,
    required this.json,
    this.averagePercent,
  });

  /// Fresh from the server, so a new Level shows without logging in again.
  final Student student;

  /// The one to take first is first.
  final List<TestToTake> toTake;

  /// Newest first, Missed ones too.
  final List<FinishedTest> finished;

  /// The Level history, newest first. The first one is the Level now.
  final List<HeldLevel> levels;

  /// Why the login can open so little now (the academy's login is paused), in
  /// the server's words; null when it can open everything.
  final String? limited;

  /// Over every finished test, or null: none, or an answer from before D-99.
  final double? averagePercent;

  /// The server's own answer, kept on the phone for when it is offline.
  final Map<String, dynamic> json;

  factory StudentTests.fromJson(Map<String, dynamic> json) => StudentTests(
    student: Student.fromJson(json['student'] as Map<String, dynamic>),
    toTake: [
      for (final t in json['toTake'] as List) TestToTake.fromJson(t as Map<String, dynamic>),
    ],
    finished: [
      for (final t in json['finished'] as List) FinishedTest.fromJson(t as Map<String, dynamic>),
    ],
    levels: [for (final l in json['levels'] as List) HeldLevel.fromJson(l as Map<String, dynamic>)],
    limited: json['limited'] as String?,
    json: json,
    averagePercent: (json['averagePercent'] as num?)?.toDouble(),
  );

  TestToTake? toTakeWith(int? id) => toTake.where((t) => t.id == id).firstOrNull;
  FinishedTest? finishedWith(int? id) => finished.where((t) => t.id == id).firstOrNull;

  /// The newest test with marks, or null.
  FinishedTest? get lastResult => finished.where((t) => !t.missed).firstOrNull;
}

class TestToTake {
  const TestToTake({
    required this.id,
    required this.name,
    required this.questionCount,
    required this.minutes,
    required this.endsAt,
    required this.secondsLeft,
    required this.nextQuestion,
    this.secondsToChange,
  });

  final int id;
  final String name;
  final int questionCount;
  final int minutes;

  /// The last moment to start it.
  final DateTime? endsAt;

  /// By the server's clock when this was loaded; null before Start.
  final int? secondsLeft;

  /// The number Continue opens, or null when only handing in is left.
  final int? nextQuestion;

  /// By the server's clock when this was loaded: how long until it leaves the
  /// list. Null when it doesn't end, or from an older server.
  final int? secondsToChange;

  bool get running => secondsLeft != null;

  factory TestToTake.fromJson(Map<String, dynamic> json) => TestToTake(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    questionCount: (json['questionCount'] as num).toInt(),
    minutes: (json['minutes'] as num).toInt(),
    endsAt: _date(json['endsAt']),
    secondsLeft: (json['secondsLeft'] as num?)?.toInt(),
    nextQuestion: (json['nextQuestion'] as num?)?.toInt(),
    secondsToChange: (json['secondsToChange'] as num?)?.toInt(),
  );
}

class FinishedTest {
  const FinishedTest({
    required this.id,
    required this.name,
    required this.missed,
    required this.endedAt,
    required this.score,
    required this.outOf,
    required this.timeTakenSeconds,
    required this.levelName,
    this._accuracyPercent,
  });

  final int id;
  final String name;

  /// It ended before the student started it.
  final bool missed;

  /// When it was handed in; for a Missed one, when it ended.
  final DateTime? endedAt;
  final int? score;
  final int? outOf;
  final int? timeTakenSeconds;

  /// The Level of its paper, which can be lower than the Level now.
  final String? levelName;

  /// Accuracy: right answers in every hundred, such as 91.7. Null without marks.
  double? get accuracy => switch ((score, outOf)) {
    (final score?, final outOf?) when outOf > 0 => 100 * score / outOf,
    _ => null,
  };

  /// To show: one decimal, rounded down. The server's, or worked out here from
  /// an answer that doesn't have it.
  double? get accuracyPercent =>
      _accuracyPercent ??
      switch (accuracy) {
        null => null,
        final accuracy => floorPercent(accuracy),
      };
  final double? _accuracyPercent;

  /// How long each sum took, in tenths of a second: 98 is 9.8 seconds. Null
  /// without the time.
  int? get tenthsPerSum => switch ((timeTakenSeconds, outOf)) {
    (final seconds?, final outOf?) when outOf > 0 => (10 * seconds / outOf).round(),
    _ => null,
  };

  factory FinishedTest.fromJson(Map<String, dynamic> json) => FinishedTest(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    missed: json['missed'] as bool,
    endedAt: _date(json['endedAt']),
    score: (json['score'] as num?)?.toInt(),
    outOf: (json['outOf'] as num?)?.toInt(),
    timeTakenSeconds: (json['timeTakenSeconds'] as num?)?.toInt(),
    levelName: json['levelName'] as String?,
    accuracyPercent: (json['accuracyPercent'] as num?)?.toDouble(),
  );
}

DateTime? _date(Object? value) => value == null ? null : DateTime.parse(value as String);
