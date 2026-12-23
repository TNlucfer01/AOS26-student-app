// AOS26: one Competition the academy entered and paid for, as this student
// sees it: their Slot, and where it is now.

enum EntryState {
  /// The Slot is still to come.
  coming('coming'),

  /// The Slot is open and the paper isn't handed in.
  open('open'),

  /// Handed in; the results aren't out yet.
  handedIn('handed_in'),
  resultsOut('results_out'),

  /// The Slot passed without a start.
  absent('absent');

  const EntryState(this.wire);

  /// The server's word.
  final String wire;
}

class CompetitionEntry {
  const CompetitionEntry({
    required this.id,
    required this.name,
    required this.state,
    required this.opensAt,
    required this.closesAt,
    required this.startBy,
    required this.secondsToChange,
    required this.questionCount,
    required this.minutes,
    required this.levelName,
  });

  /// The Competition's id.
  final int id;
  final String name;
  final EntryState state;

  /// The student's own Slot.
  final DateTime opensAt;
  final DateTime closesAt;

  /// The last moment to start and still get every minute.
  final DateTime startBy;

  /// By the server's clock when this was loaded: when [state] changes by
  /// itself. Null when it doesn't.
  final int? secondsToChange;
  final int questionCount;
  final int minutes;

  /// The Level of their paper.
  final String levelName;

  factory CompetitionEntry.fromJson(Map<String, dynamic> json) => CompetitionEntry(
    id: (json['id'] as num).toInt(),
    name: json['name'] as String,
    state: EntryState.values.firstWhere((s) => s.wire == json['state']),
    opensAt: DateTime.parse(json['opensAt'] as String),
    closesAt: DateTime.parse(json['closesAt'] as String),
    startBy: DateTime.parse(json['startBy'] as String),
    secondsToChange: (json['secondsToChange'] as num?)?.toInt(),
    questionCount: (json['questionCount'] as num).toInt(),
    minutes: (json['minutes'] as num).toInt(),
    levelName: json['levelName'] as String,
  );
}
