// AOS26: the Tests tab (T-1, T-2). Home and Progress build on it, because they
// show the same tests in the same states: loading, offline, failed or loaded.

import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/sitting_status.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/what_now.dart';
import '../../core/loaded_viewmodel.dart';
import '../../take_test/view_models/sitting_rules.dart';

class TestsViewModel extends LoadedViewModel<StudentTests> {
  TestsViewModel({required TestsRepository testsRepository})
    : _repository = testsRepository,
      super(testsRepository, testsRepository.list);

  final TestsRepository _repository;

  /// Why the login can open so little now, or null.
  String? get limited => _repository.limited;

  SittingStatus _status(int testId) =>
      _repository.sittings.statusOf(_repository.sittings.idOf(testId));

  /// The phone has answers of [test] that the server doesn't have yet.
  bool answersWait(TestToTake test) => _status(test.id) is AnswersWait;

  /// What becomes of the answers of [test] on this phone.
  String waitingWords(TestToTake test) =>
      SittingRules.test.waiting(noInternet: _status(test.id).noInternet);

  WhatNow whatNow(TestToTake test) => _repository.whatNow(test);

  /// Tests that moved to another phone before this one had sent its answers.
  List<String> get lostAnswersIn => [
    for (final t in value?.toTake ?? const <TestToTake>[])
      if (_lostAnswers(t.id)) t.name,
    for (final t in value?.finished ?? const <FinishedTest>[])
      if (_lostAnswers(t.id)) t.name,
  ];

  /// Finished tests with answers from this phone that arrived too late, such as
  /// when it was opened again later.
  List<({String name, String words})> get lateAnswersIn => [
    for (final t in value?.finished ?? const <FinishedTest>[])
      if (_repository.sittings.lateAnswers(_repository.sittings.idOf(t.id)) case final n when n > 0)
        (name: t.name, words: SittingRules.test.tooLate(n)),
  ];

  bool _lostAnswers(int testId) => switch (_status(testId)) {
    OnOtherPhone(:final lostAnswers) => lostAnswers,
    _ => false,
  };
}
