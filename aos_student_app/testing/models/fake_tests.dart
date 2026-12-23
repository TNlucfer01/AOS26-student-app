// AOS26: pretend tests, as the server sends them.

Map<String, dynamic> fakeToTake(
  int id,
  String name, {
  int questions = 50,
  int minutes = 10,
  Duration endsIn = const Duration(days: 3),
}) => {
  'id': id,
  'name': name,
  'questionCount': questions,
  'minutes': minutes,
  'endsAt': DateTime.now().toUtc().add(endsIn).toIso8601String(),
  'deadline': null,
};

Map<String, dynamic> fakeFinished(
  int id,
  String name, {
  int score = 46,
  String day = '2026-12-18',
}) => {
  'id': id,
  'name': name,
  'missed': false,
  'endedAt': '${day}T10:00:00.000Z',
  'score': score,
  'outOf': 50,
  'timeTakenSeconds': 492,
};

Map<String, dynamic> fakeMissed(int id, String name) => {
  'id': id,
  'name': name,
  'missed': true,
  'endedAt': '2026-11-30T10:00:00.000Z',
  'score': null,
  'outOf': 50,
  'timeTakenSeconds': null,
};
