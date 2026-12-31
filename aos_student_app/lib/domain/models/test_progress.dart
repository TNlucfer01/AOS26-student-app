// AOS26: what the Progress tab shows, worked out from the finished tests.
// Assessments only (SD-18), and never a Missed one: it has no marks.

import '../../utils/percent.dart';
import 'student_tests.dart';

class TestProgress {
  TestProgress(StudentTests tests)
    : taken = [
        for (final t in tests.finished)
          if (!t.missed) t,
      ],
      _average = tests.averagePercent;

  /// Every test with marks, newest first.
  final List<FinishedTest> taken;

  /// The last 6, oldest first, for the graphs.
  List<FinishedTest> get last => taken.take(6).toList().reversed.toList();

  final double? _average;

  /// The server's; worked out here from an answer that doesn't have it. Null
  /// when no test says out of how many it was.
  double? get averagePercent {
    if (_average != null) return _average;
    final percents = [for (final t in taken) ?t.accuracy];
    if (percents.isEmpty) return null;
    return floorPercent(percents.reduce((a, b) => a + b) / percents.length);
  }

  /// The newest of them, if two are as good.
  FinishedTest? get best {
    FinishedTest? best;
    for (final t in taken) {
      if (t.accuracy case final percent? when percent > (best?.accuracy ?? -1)) best = t;
    }
    return best;
  }
}
