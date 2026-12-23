// AOS26: names of the screens opened on top of the tabs. A screen that shows
// one thing has its id in the name, as in the Academy app.

abstract final class Routes {
  static const profile = '/profile';
  static const messages = '/messages';

  /// The Level history, from a message about a new Level.
  static const levels = '/levels';

  /// One message in full, e.g. `/messages/12`.
  static String message(int id) => '/messages/$id';

  static int? messageIdIn(String? name) => _matchId('/messages/:id', name);

  /// One Competition: the exam times, e.g. `/competitions/7`.
  static String competition(int id) => '/competitions/$id';

  /// Sit its exam, e.g. `/competitions/7/exam`.
  static String sitExam(int id) => '/competitions/$id/exam';

  static int? sitExamIdIn(String? name) => _matchId('/competitions/:id/exam', name);

  static int? competitionIdIn(String? name) => _matchId('/competitions/:id', name);

  /// Take one test, from the rules to the marks, e.g. `/tests/9`.
  static String takeTest(int id) => '/tests/$id';

  static int? takeTestIdIn(String? name) => _matchId('/tests/:id', name);

  /// The marks of a finished test, e.g. `/tests/9/marks`.
  static String marks(int id) => '/tests/$id/marks';

  static int? marksIdIn(String? name) => _matchId('/tests/:id/marks', name);

  /// Every question of a finished test, e.g. `/tests/9/questions`.
  static String everyQuestion(int id) => '/tests/$id/questions';

  static int? everyQuestionIdIn(String? name) => _matchId('/tests/:id/questions', name);

  /// An id as the server makes them: 1 or more, at most 10 digits, no leading
  /// zero.
  static const _id = '([1-9][0-9]{0,9})';

  static int? _matchId(String template, String? name) {
    final match = RegExp('^${template.replaceFirst(':id', _id)}\$').firstMatch(name ?? '');
    return match == null ? null : int.parse(match.group(1)!);
  }
}
