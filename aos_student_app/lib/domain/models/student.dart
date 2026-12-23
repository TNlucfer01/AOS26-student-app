// AOS26: the student who is logged in, as the server sends it.

class Student {
  const Student({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.level,
    required this.levelName,
    required this.academyName,
    required this.academyPhone,
    required this.academyWhatsapp,
  });

  final int id;
  final String name;
  final String rollNumber;
  final int level;

  /// The server's words for the level, such as "Level 2" or "Pre-level".
  final String levelName;
  final String academyName;

  /// 10 digits. WhatsApp is the phone number when the academy has no other.
  final String academyPhone;
  final String academyWhatsapp;

  /// The name in "Hi, Anu". A first name that is only an initial keeps the rest.
  String get shortName {
    final first = name.split(' ').first;
    return first.replaceAll('.', '').length > 1 ? first : name;
  }

  factory Student.fromJson(Map<String, dynamic> json) => Student(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    rollNumber: json['rollNumber'] as String,
    level: (json['level'] as num).toInt(),
    levelName: json['levelName'] as String,
    academyName: json['academyName'] as String,
    academyPhone: json['academyPhone'] as String,
    academyWhatsapp: json['academyWhatsapp'] as String,
  );
}
