// AOS26: the Tests tab (T-1, T-2). Home builds on it, because it shows the
// same tests in the same states: loading, offline, failed or loaded.

import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/freshness.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/what_now.dart';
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

  Freshness get freshness => _repository.freshness;

  /// The phone has answers of [test] that the server doesn't have yet.
  bool hasUnsent(TestToTake test) => _repository.hasUnsent(test.id);

  WhatNow whatNow(TestToTake test) => whatNowForTest(
    test,
    handInWaits: _repository.handInWaits(test.id),
    offline: freshness is Offline,
  );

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
