// AOS26: names of the screens opened on top of the tabs. A screen that shows
// one thing has its id in the name, as in the Academy app.

abstract final class Routes {
  static const profile = '/profile';
  static const messages = '/messages';

  /// The Level history, from a message about a new Level.
  static const levels = '/levels';

  /// One message in full, e.g. `/messages/12`.
  static String message(int id) => '/messages/$id';

  /// The same from a pressed alert, e.g. `/messages/12/go`: it goes on to the
  /// test it is about (SD-26).
  static String pressedMessage(int id) => '/messages/$id/go';

  /// One Competition: the exam times, e.g. `/competitions/7`.
  static String competition(int id) => '/competitions/$id';

  /// Sit its exam, e.g. `/competitions/7/exam`.
  static String sitExam(int id) => '/competitions/$id/exam';

  /// Take one test, from the rules to the marks, e.g. `/tests/9`.
  static String takeTest(int id) => '/tests/$id';

  /// The marks of a finished test, e.g. `/tests/9/marks`.
  static String marks(int id) => '/tests/$id/marks';

  /// Every question of a finished test, e.g. `/tests/9/questions`.
  static String everyQuestion(int id) => '/tests/$id/questions';

  /// The same, starting on the sums that were not right, e.g. `/tests/9/not-right`.
  static String notRight(int id) => '/tests/$id/not-right';

  /// An id as the server makes them: 1 or more, at most 10 digits, no leading
  /// zero.
  static const _id = '([1-9][0-9]{0,9})';

  /// The id in [name] when it is a name like [pattern] (`/tests/:id`), 0 when
  /// the pattern has no id, or null when it is another page.
  static int? match(String pattern, String? name) {
    final match = RegExp('^${pattern.replaceFirst(':id', _id)}\$').firstMatch(name ?? '');
    if (match == null) return null;
    return match.groupCount == 0 ? 0 : int.parse(match.group(1)!);
  }
}
