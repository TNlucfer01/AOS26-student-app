// AOS26: the Tests tab (T-1, T-2). Home builds on it, because it shows the
// same tests in the same states: loading, offline, failed or loaded.

import 'package:flutter/foundation.dart';

import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/freshness.dart';
import '../../../domain/models/sitting_status.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/what_now.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class TestsViewModel extends ChangeNotifier {
  TestsViewModel({required TestsRepository testsRepository}) : _repository = testsRepository {
    load = Command0<void>(loadPage);
    _repository.addListener(notifyListeners);
    _repository.sittings.addListener(notifyListeners);
    load.execute();
  }

  final TestsRepository _repository;

  late final Command0<void> load;

  /// What [load] does: on opening, pulling down and Try again.
  @protected
  Future<Result<void>> loadPage() => _repository.load();

  Future<void> reload() => _repository.reload();

  /// The last tests loaded, or null before the first time.
  StudentTests? get tests => _repository.tests;
  DateTime? get loadedAt => _repository.loadedAt;

  Freshness get freshness => _repository.freshness;

  /// The phone has answers of [test] that the server doesn't have yet.
  bool answersWait(TestToTake test) => _repository.sittings.statusOf(test.id) is AnswersWait;

  WhatNow whatNow(TestToTake test) => _repository.whatNow(test);

  /// Tests that moved to another phone before this one had sent its answers.
  List<String> get lostAnswersIn => [
    for (final t in tests?.toTake ?? const <TestToTake>[])
      if (_lostAnswers(t.id)) t.name,
    for (final t in tests?.finished ?? const <FinishedTest>[])
      if (_lostAnswers(t.id)) t.name,
  ];

  bool _lostAnswers(int testId) => switch (_repository.sittings.statusOf(testId)) {
    OnOtherPhone(:final lostAnswers) => lostAnswers,
    _ => false,
  };

  @override
  void dispose() {
    _repository.removeListener(notifyListeners);
    _repository.sittings.removeListener(notifyListeners);
    load.dispose();
    super.dispose();
  }
}
