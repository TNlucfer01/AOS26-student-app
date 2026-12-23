// AOS26: one Level of a student's Level history, and when it began.

class LevelChange {
  const LevelChange({required this.level, required this.levelName, required this.since});

  final int level;

  /// The server's words, such as "Level 2" or "Pre-level".
  final String levelName;

  /// The day they moved to it; for their first Level, the day they joined.
  final DateTime since;

  factory LevelChange.fromJson(Map<String, dynamic> json) => LevelChange(
    level: (json['level'] as num).toInt(),
    levelName: json['levelName'] as String,
    since: DateTime.parse(json['since'] as String),
  );
}
