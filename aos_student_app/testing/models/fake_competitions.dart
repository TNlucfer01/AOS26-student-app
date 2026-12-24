// AOS26: pretend Competitions of one student, as the server sends them.

import 'package:aos_student_app/utils/dates.dart';

/// A Slot of one hour from [hour] in India on [day] ("2099-01-20"), or
/// [daysAhead] of today.
Map<String, dynamic> fakeCompetition(
  int id,
  String name, {
  String state = 'coming',
  String? day,
  int daysAhead = 28,
  int hour = 10,
  int minutes = 30,
  int? secondsToChange,
  bool? fullTime,
  bool started = false,
}) {
  final today = phoneNow().toUtc().add(const Duration(hours: 5, minutes: 30));
  final date = day == null
      ? DateTime.utc(today.year, today.month, today.day + daysAhead)
      : DateTime.parse('${day}T00:00:00Z');
  final opens = date.add(Duration(hours: hour)).subtract(const Duration(hours: 5, minutes: 30));
  final closes = opens.add(const Duration(hours: 1));
  return {
    'id': id,
    'name': name,
    'state': state,
    'opensAt': opens.toIso8601String(),
    'closesAt': closes.toIso8601String(),
    'startBy': closes.subtract(Duration(minutes: minutes)).toIso8601String(),
    'fullTime': fullTime ?? (state == 'coming' || state == 'open'),
    'started': started,
    'secondsToChange': secondsToChange,
    'questionCount': 100,
    'minutes': minutes,
    'levelName': 'Level 2',
    'result': state == 'results_out'
        ? {'score': 94, 'outOf': 100, 'timeTakenSeconds': 1120, 'rankInLevel': 3}
        : null,
  };
}
