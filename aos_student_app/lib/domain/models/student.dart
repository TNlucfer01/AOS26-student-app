// AOS26: the student who is logged in, as the server sends it.

class Student {
  const Student({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.level,
    required this.levelName,
    required this.academyName,
  });

  final int id;
  final String name;
  final String rollNumber;
  final int level;

  /// The server's words for the level, such as "Level 2" or "Pre-level".
  final String levelName;
  final String academyName;

  factory Student.fromJson(Map<String, dynamic> json) => Student(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    rollNumber: json['rollNumber'] as String,
    level: (json['level'] as num).toInt(),
    levelName: json['levelName'] as String,
    academyName: json['academyName'] as String,
  );
}
