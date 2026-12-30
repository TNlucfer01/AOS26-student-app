// AOS26: pretend students for tests, with the facts the fake server needs.

import 'fake_tests.dart';

/// One Level of the Level history, from 11:30 AM on [day] in India.
Map<String, dynamic> fakeLevel(int level, String day) => {
  'level': level,
  'levelName': level == 0 ? 'Pre-level' : 'Level $level',
  'since': '${day}T06:00:00.000Z',
};

class FakeStudent {
  FakeStudent({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.password,
    required this.level,
    this.archived = false,
  });

  final int id;
  final String name;
  final String rollNumber;
  final String password;
  final int level;
  bool archived;

  /// Still waiting for the academy's approval.
  bool waitingApproval = false;

  /// The academy's login is paused. A test that was started can be finished.
  bool loginPaused = false;

  /// The Competition they have a paid exam in today, which a pause leaves open.
  int? examToday;

  /// Wrong passwords in a row; 5 lock the login until the test sets it back.
  int wrongTries = 0;

  /// As the server sends them (fake_tests.dart).
  List<Map<String, dynamic>> toTake = [];
  List<Map<String, dynamic>> finished = [];

  /// This month as the server sends it (fake_tests.dart); null on an older server.
  Map<String, dynamic>? month;

  /// The Level history as the server sends it, newest first.
  late List<Map<String, dynamic>> levels = [fakeLevel(level, '2026-06-02')];

  /// As the server sends them, newest first (fake_messages.dart).
  List<Map<String, dynamic>> messages = [];

  /// Their Competitions as the server sends them (fake_competitions.dart).
  List<Map<String, dynamic>> competitions = [];

  /// The messages the academy sees as Seen.
  List<int> opened = [];

  /// The papers of the tests to take, by test id (fake_tests.dart).
  Map<int, FakePaper> papers = {};

  /// The papers of the exams whose Slot is open, by Competition id.
  Map<int, FakePaper> examPapers = {};
}

List<FakeStudent> defaultFakeStudents() => [
  FakeStudent(id: 1, name: 'Anu Kumar', rollNumber: 'AB10042', password: 'anu password', level: 2),
  FakeStudent(
    id: 2,
    name: 'Ravi Kumar',
    rollNumber: 'AB10043',
    password: 'ravi password',
    level: 5,
  ),
];
