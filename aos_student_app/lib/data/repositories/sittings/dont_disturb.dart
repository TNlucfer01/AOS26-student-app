// AOS26: whether the time of a test or an exam runs, for what must not get in
// its way: a pressed Phone alert and "A new version is ready".

import '../competitions/competitions_repository.dart';
import '../tests/tests_repository.dart';

class DontDisturb {
  DontDisturb({required this._tests, required this._competitions});

  final TestsRepository _tests;
  final CompetitionsRepository _competitions;

  /// The student is on a sum now: open nothing over it.
  bool get answering => _tests.sittings.answering || _competitions.sittings.answering;

  /// A test runs or an exam is open, also while its page is closed.
  bool get timeRuns =>
      (_tests.tests?.toTake.any((t) => _tests.whatNow(t).timeRuns) ?? false) ||
      _competitions.openExams.isNotEmpty;
}
