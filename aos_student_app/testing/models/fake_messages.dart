// AOS26: pretend messages, as the server sends them.

import 'package:aos_student_app/utils/dates.dart';

Map<String, dynamic> fakeMessage(
  int id,
  String title, {
  String kind = 'test',
  String text = 'Hello,\n\nSri Abacus Academy has sent Anu a test.\n\nSri Abacus Academy',
  DateTime? sentAt,
  bool seen = false,
  int? testId,
  int? competitionId,
}) => {
  'id': id,
  'kind': kind,
  'title': title,
  'text': text,
  'sentAt': (sentAt ?? phoneNow()).toUtc().toIso8601String(),
  'seen': seen,
  'testId': testId,
  'competitionId': competitionId,
};
