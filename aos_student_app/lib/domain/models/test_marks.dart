// AOS26: the marks of a test the student handed in.

class TestMarks {
  const TestMarks({
    required this.name,
    required this.takenAt,
    required this.timeUp,
    required this.score,
    required this.outOf,
    required this.wrong,
    required this.skipped,
    required this.accuracyPercent,
    required this.timeTakenSeconds,
  });

  final String name;

  /// When it was handed in.
  final DateTime takenAt;

  /// The time ran out, so it was handed in for the student.
  final bool timeUp;

  /// How many are right.
  final int score;
  final int outOf;
  final int wrong;
  final int skipped;
  final num accuracyPercent;
  final int timeTakenSeconds;

  factory TestMarks.fromJson(Map<String, dynamic> json) => TestMarks(
    name: json['name'] as String,
    takenAt: DateTime.parse(json['takenAt'] as String),
    timeUp: json['timeUp'] as bool,
    score: (json['score'] as num).toInt(),
    outOf: (json['outOf'] as num).toInt(),
    wrong: (json['wrong'] as num).toInt(),
    skipped: (json['skipped'] as num).toInt(),
    accuracyPercent: json['accuracyPercent'] as num,
    timeTakenSeconds: (json['timeTakenSeconds'] as num).toInt(),
  );
}
