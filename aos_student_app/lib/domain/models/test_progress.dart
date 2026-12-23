// AOS26: what the Progress tab shows, worked out from the finished tests.
// Assessments only (SD-18), and never a Missed one: it has no marks.

import 'student_tests.dart';

class TestProgress {
  TestProgress(StudentTests tests)
    : taken = [
        for (final t in tests.finished)
          if (!t.missed) t,
      ];

  /// Every finished test, newest first.
  final List<FinishedTest> taken;

  /// The last 6, oldest first, for the graphs.
  List<FinishedTest> get last => taken.take(6).toList().reversed.toList();

  /// Null when no test says out of how many it was.
  int? get averagePercent {
    final percents = [for (final t in taken) ?t.exactPercent];
    if (percents.isEmpty) return null;
    return (percents.reduce((a, b) => a + b) / percents.length).floor();
  }

  /// The newest of them, if two are as good.
  FinishedTest? get best {
    FinishedTest? best;
    for (final t in taken) {
      if (t.exactPercent case final percent? when percent > (best?.exactPercent ?? -1)) best = t;
    }
    return best;
  }
}
