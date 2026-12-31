// AOS26: pretend tests, as the server sends them.

import 'package:aos_student_app/utils/dates.dart';
import 'package:aos_student_app/utils/percent.dart';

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
  'endsAt': phoneNow().toUtc().add(endsIn).toIso8601String(),
  'deadline': null,
  'secondsLeft': null,
  'nextQuestion': null,
  'secondsToChange': endsIn.isNegative ? 0 : endsIn.inSeconds,
};

Map<String, dynamic> fakeFinished(
  int id,
  String name, {
  int score = 46,
  int outOf = 50,
  String day = '2026-12-18',
  int seconds = 492,
  int level = 2,
}) => {
  'id': id,
  'name': name,
  'missed': false,
  'endedAt': '${day}T10:00:00.000Z',
  'score': score,
  'outOf': outOf,
  'accuracyPercent': floorPercent(score / outOf * 100),
  'timeTakenSeconds': seconds,
  'levelName': 'Level $level',
};

Map<String, dynamic> fakeMissed(int id, String name) => {
  'id': id,
  'name': name,
  'missed': true,
  'endedAt': '2026-11-30T10:00:00.000Z',
  'score': null,
  'outOf': 50,
  'accuracyPercent': null,
  'timeTakenSeconds': null,
  'levelName': 'Level 2',
};

/// A good month, with everything the card can say.
Map<String, dynamic> fakeMonth({int taken = 4, int missed = 1, int? lastMonthPercent = 80}) => {
  'name': 'December 2026',
  'taken': taken,
  'missed': missed,
  'averagePercent': taken == 0 ? null : 88,
  'lastMonthPercent': lastMonthPercent,
  'strongest': {
    'type': 'add_sub',
    'typeWords': 'Add/sub',
    'right': 92,
    'total': 100,
    'percent': 92,
  },
  'weakest': {'type': 'divide', 'typeWords': 'Divide', 'right': 61, 'total': 100, 'percent': 61},
  'newLevelName': 'Level 2',
  'bestYet': {'testName': 'Weekly 14', 'percent': 94},
};

/// A question the way the server keeps it: with the right answer, which never
/// leaves the server.
typedef FakeQuestion = ({String type, List<num> numbers, num answer});

/// One student's paper and what they did on it.
class FakePaper {
  FakePaper(this.name, this.questions, {this.level = 2, this.secondsLeft = 600});

  final String name;
  final List<FakeQuestion> questions;
  final int level;

  /// What the server's clock says at the next Start.
  int secondsLeft;
  final Map<int, num> answers = {};
  final Set<int> skipped = {};

  /// Every answer and Skip in the order it arrived, with the time left when
  /// it was given.
  final List<(int question, int secondsLeft)> arrived = [];
  int starts = 0;

  /// The key of the phone that holds the test. Set it to something else to
  /// move the test to another phone.
  String? phoneKey;

  /// Handed in: by the student, or by the clock ([runOut]).
  bool handedIn = false;

  /// The test ended before the student pressed Start.
  bool ended = false;

  /// The time left the phone sent with the hand-in.
  int? handedInAt;
  bool timeUp = false;

  /// How long ago the time ran out.
  int _minutesLate = 0;

  /// The time runs out by the server's clock, which then hands it in.
  void runOut({int minutesLate = 0}) {
    handedIn = true;
    timeUp = true;
    _minutesLate = minutesLate;
  }

  /// Given or pressed in time, and arrived at most 10 minutes late (SD-6).
  bool lateButInTime(int? secondsLeft) => timeUp && (secondsLeft ?? 0) > 0 && _minutesLate <= 10;

  /// The test has ended for everyone, so the right answers are sent.
  bool answersOpen = false;

  /// When the server expects that, if not yet.
  DateTime? answersExpectedAt;

  String get _deadline => phoneNow().toUtc().add(Duration(seconds: secondsLeft)).toIso8601String();

  /// What the list of tests says once it was started.
  Map<String, dynamic>? get running {
    if (starts == 0) return null;
    final next = [
      for (var n = 1; n <= questions.length; n++)
        if (!answers.containsKey(n) && !skipped.contains(n)) n,
    ];
    return {'deadline': _deadline, 'secondsLeft': secondsLeft, 'nextQuestion': next.firstOrNull};
  }

  /// Once it is handed in, the list of finished tests has it.
  Map<String, dynamic> finished(int id) {
    final marks = this.marks(id)['marks'] as Map<String, dynamic>;
    return {
      'id': id,
      'name': name,
      'missed': false,
      'endedAt': marks['takenAt'],
      'score': marks['score'],
      'outOf': marks['outOf'],
      'accuracyPercent': floorPercent((marks['score'] as int) / (marks['outOf'] as int) * 100),
      'timeTakenSeconds': marks['timeTakenSeconds'],
      'levelName': 'Level $level',
    };
  }

  Map<String, dynamic> started(int id, {required bool isExam}) => {
    'test': {
      if (!isExam) ...{'id': id, 'name': name, 'deadline': _deadline},
      'level': level,
      'secondsLeft': secondsLeft,
    },
    'questions': [
      for (final (i, q) in questions.indexed)
        {
          'id': i + 1,
          'position': i + 1,
          'type': q.type,
          'numbers': q.numbers,
          'answerGiven': answers[i + 1],
          'skipped': skipped.contains(i + 1) && !answers.containsKey(i + 1),
        },
    ],
  };

  Map<String, dynamic> marks(int id) {
    final score = answers.entries.where((a) => questions[a.key - 1].answer == a.value).length;
    return {
      'marks': {
        'id': id,
        'name': name,
        'takenAt': '2026-12-18T10:00:00.000Z',
        'timeUp': timeUp,
        'score': score,
        'outOf': questions.length,
        'wrong': answers.length - score,
        'skipped': questions.length - answers.length,
        'accuracyPercent': questions.isEmpty ? 0 : 100 * score / questions.length,
        'timeTakenSeconds': 528,
      },
    };
  }

  Map<String, dynamic> review(int id) => {
    ...marks(id),
    'rightAnswers': {
      'open': answersOpen,
      'expectedAt': answersOpen ? null : answersExpectedAt?.toUtc().toIso8601String(),
    },
    'questions': [
      for (final (i, q) in questions.indexed)
        {
          'position': i + 1,
          'type': q.type,
          'numbers': q.numbers,
          'answerGiven': answers[i + 1],
          'result': switch (answers[i + 1]) {
            null => 'skipped',
            final given => given == q.answer ? 'right' : 'wrong',
          },
          if (answersOpen) 'rightAnswer': q.answer,
        },
    ],
  };
}
