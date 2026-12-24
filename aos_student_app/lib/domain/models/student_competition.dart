// AOS26: one Competition the academy entered and paid for, as this student
// sees it: their Slot, and where it is now.

import 'wire.dart';

enum CompetitionState {
  /// The Slot is still to come.
  coming('coming'),

  /// The Slot is open and the paper isn't handed in.
  open('open'),

  /// Handed in; the results aren't out yet.
  handedIn('handed_in'),
  resultsOut('results_out'),

  /// The Slot passed without a start.
  absent('absent'),

  /// One a newer server sends and this app doesn't know.
  unknown(null);

  const CompetitionState(this.wire);

  /// The server's word.
  final String? wire;

  static final _words = {for (final state in values) ?state.wire: state};
  static CompetitionState fromWire(Object? word) => readWord(_words, word, unknown: unknown);
}

/// What the student got, once the results are out.
class ExamResult {
  const ExamResult({
    required this.score,
    required this.outOf,
    required this.timeTakenSeconds,
    required this.rankInLevel,
  });

  final int score;
  final int outOf;
  final int timeTakenSeconds;
  final int rankInLevel;

  /// Null when anything is missing, so one odd result can't break the list.
  static ExamResult? fromJson(Object? json) => switch (json) {
    {
      'score': final int score,
      'outOf': final int outOf,
      'timeTakenSeconds': final int timeTakenSeconds,
      'rankInLevel': final int rankInLevel,
    } =>
      ExamResult(
        score: score,
        outOf: outOf,
        timeTakenSeconds: timeTakenSeconds,
        rankInLevel: rankInLevel,
      ),
    _ => null,
  };
}

class StudentCompetition {
  const StudentCompetition({
    required this.id,
    required this.name,
    required this.state,
    required this.opensAt,
    required this.closesAt,
    required this.startBy,
    required this.fullTime,
    required this.started,
    required this.secondsToChange,
    required this.questionCount,
    required this.minutes,
    required this.levelName,
    required this.result,
  });

  /// The Competition's id.
  final int id;
  final String name;
  final CompetitionState state;

  /// The student's own Slot.
  final DateTime opensAt;
  final DateTime closesAt;

  /// The last moment to start and still get every minute.
  final DateTime startBy;

  /// By the server's clock: [startBy] is still to come.
  final bool fullTime;

  /// The student is inside the exam, which still runs.
  final bool started;

  /// By the server's clock when this was loaded: when [state]
  /// or [fullTime] changes by itself. Null when neither does.
  final int? secondsToChange;
  final int questionCount;
  final int minutes;

  /// The Level of their paper.
  final String levelName;

  /// Only with [CompetitionState.resultsOut]; null before.
  final ExamResult? result;

  factory StudentCompetition.fromJson(Map<String, dynamic> json) => StudentCompetition(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    state: CompetitionState.fromWire(json['state']),
    opensAt: DateTime.parse(json['opensAt'] as String),
    closesAt: DateTime.parse(json['closesAt'] as String),
    startBy: DateTime.parse(json['startBy'] as String),
    fullTime: json['fullTime'] as bool,
    started: json['started'] as bool,
    secondsToChange: (json['secondsToChange'] as num?)?.toInt(),
    questionCount: (json['questionCount'] as num).toInt(),
    minutes: (json['minutes'] as num).toInt(),
    levelName: json['levelName'] as String,
    result: ExamResult.fromJson(json['result']),
  );
}
