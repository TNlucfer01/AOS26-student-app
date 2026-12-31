// AOS26: how the student's month goes, for a parent to read in a few seconds
// (server D-95). Assessments only (SD-18), and never a rank (SD-9).

/// One type of sum and how much of it was right.
typedef TypeMarks = ({String words, double percent});

class MonthReport {
  const MonthReport({
    required this.name,
    required this.taken,
    required this.missed,
    required this.averagePercent,
    required this.lastMonthPercent,
    required this.strongest,
    required this.weakest,
    required this.newLevelName,
    required this.bestYet,
  });

  /// "December 2026".
  final String name;
  final int taken;
  final int missed;

  /// Null without a test this month, and [lastMonthPercent] without one then.
  final double? averagePercent;
  final double? lastMonthPercent;

  /// Both null when there is only one type, or all are the same.
  final TypeMarks? strongest;
  final TypeMarks? weakest;

  /// The Level the student moved up to this month, or null.
  final String? newLevelName;

  /// A test of this month that beat every one before it, or null.
  final ({String testName, double percent})? bestYet;

  bool get hasTests => taken > 0 || missed > 0;

  factory MonthReport.fromJson(Map<String, dynamic> json) {
    final month = json['month'] as Map<String, dynamic>;
    int number(String key) => (month[key] as num).toInt();
    double? percent(String key) => (month[key] as num?)?.toDouble();
    return MonthReport(
      name: month['name'] as String,
      taken: number('taken'),
      missed: number('missed'),
      averagePercent: percent('averagePercent'),
      lastMonthPercent: percent('lastMonthPercent'),
      strongest: _type(month['strongest']),
      weakest: _type(month['weakest']),
      newLevelName: month['newLevelName'] as String?,
      bestYet: switch (month['bestYet']) {
        {'testName': final String testName, 'percent': final num percent} => (
          testName: testName,
          percent: percent.toDouble(),
        ),
        _ => null,
      },
    );
  }

  static TypeMarks? _type(Object? json) => switch (json) {
    {'typeWords': final String words, 'percent': final num percent} => (
      words: words,
      percent: percent.toDouble(),
    ),
    _ => null,
  };
}
