// AOS26: the Tests tab (T-1, T-2). Home builds on it, because it shows the
// same tests in the same states: loading, offline, failed or loaded.

import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/tests/tests_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/student_tests.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class TestsViewModel extends ChangeNotifier {
  TestsViewModel({required TestsRepository testsRepository}) : _repository = testsRepository {
    load = Command0<void>(loadPage);
    _repository.addListener(notifyListeners);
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

  bool get failed => _repository.problem != null;

  /// [tests] may be out of date, so the page says when they are from. A load
  /// that follows another within a minute doesn't count.
  bool get mayBeOld =>
      failed ||
      _repository.refreshing &&
          DateTime.now().difference(loadedAt ?? DateTime.now()) >= const Duration(minutes: 1);

  /// It failed because the server can't be reached.
  bool get offline => switch (_repository.problem) {
    ApiException(code: ApiErrorCodes.offline) => true,
    _ => false,
  };

  /// The phone has answers of [test] that the server doesn't have yet.
  bool hasUnsent(TestToTake test) => _repository.hasUnsent(test.id);

  /// The student handed [test] in without internet.
  bool handInWaits(TestToTake test) => _repository.handInWaits(test.id);

  /// Tests that moved to another phone before this one had sent its answers.
  List<String> get lostAnswersIn => [
    for (final t in tests?.toTake ?? const <TestToTake>[])
      if (_repository.lostAnswers(t.id)) t.name,
    for (final t in tests?.finished ?? const <FinishedTest>[])
      if (_repository.lostAnswers(t.id)) t.name,
  ];

  /// The time left of a running test: what the server said, less the time since.
  int secondsLeftOf(TestToTake test) {
    final since = DateTime.now().difference(loadedAt ?? DateTime.now()).inSeconds;
    return max(0, test.secondsLeft! - max(0, since));
  }

  @override
  void dispose() {
    _repository.removeListener(notifyListeners);
    load.dispose();
    super.dispose();
  }
}
