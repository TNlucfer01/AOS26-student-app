// AOS26: what the server says after Hand in.

import 'test_marks.dart';

class HandedIn {
  const HandedIn({required this.timeUp, required this.marks});

  /// The time ran out, so it was handed in for the student.
  final bool timeUp;

  /// Null for an exam: they come when Markitech releases the results.
  final TestMarks? marks;
}
