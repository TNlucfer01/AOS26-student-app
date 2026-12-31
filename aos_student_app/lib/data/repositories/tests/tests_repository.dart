// AOS26: the student's tests, for Home, the Tests tab and Progress. All read this one
// copy, so they always agree.

import 'dart:async';

import '../../../domain/models/freshness.dart';
import '../../../domain/models/month_report.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_review.dart';
import '../../../domain/models/what_now.dart';
import '../../../utils/dates.dart';
import '../../../utils/quiet_notifier.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/last_loaded_storage_service.dart';
import '../auth/auth_repository.dart';
import '../loaded_list.dart';
import '../sittings/sitting_repository.dart';

class TestsRepository extends QuietNotifier {
  TestsRepository({
    required ApiClient apiClient,
    required LastLoadedStorageService lastLoaded,
    required this._auth,
    required this.sittings,
  }) : _api = apiClient,
       _storage = lastLoaded {
    sittings
      ..onListChanged = list.reload
      ..addListener(notifyListeners);
  }

  final ApiClient _api;
  final LastLoadedStorageService _storage;
  final AuthRepository _auth;

  /// Taking one of them. It ends with this list.
  final SittingRepository sittings;

  late final LoadedList<StudentTests> list = LoadedList(
    session: _api.session,
    // Just opened or just logged in: show the phone's own copy meanwhile.
    onNewLogin: (token) async => switch (await _storage.read(token)) {
      final saved? => (value: saved.tests, at: saved.at),
      null => null,
    },
    fetch: () async {
      await sittings.sendUnsent(); // first, so the list counts them
      return _api.getTests();
    },
    onAnswer: (answer) {
      if (answer case Ok(:final value)) {
        _auth.updateStudent(value.student, limited: value.limited);
        unawaited(
          _storage.write(_api.session.token!, LastLoaded(tests: value, at: list.loadedAt!)),
        );
        // It counts the same tests. A paused login can't open it.
        if (value.limited == null) unawaited(_month.load());
      }
    },
    secondsToChange: _secondsToChange,
    onChanged: notifyListeners,
  );

  /// A running test's time is up, or one can't be started any more.
  static int? _secondsToChange(StudentTests tests) {
    final changes = [
      for (final test in tests.toTake)
        if (test.secondsLeft case final seconds?)
          seconds
        else if (test.secondsToChange case final seconds?)
          // It ended, but the server hasn't moved it yet: ask now and then.
          seconds > 0 ? seconds : 30
        // An older server doesn't say, so the phone's clock has to do.
        else if (test.endsAt?.difference(phoneNow()).inSeconds case final seconds?)
          // Passed by the phone's clock, but not by the server's: ask now and then.
          seconds >= 0 ? seconds + 1 : 30,
    ]..sort();
    return changes.firstOrNull;
  }

  StudentTests? get tests => list.value;

  /// Loads after [list], so both count the same tests.
  late final LoadedList<MonthReport> _month = LoadedList(
    session: _api.session,
    fetch: _api.getMonth,
    onChanged: notifyListeners,
  );

  /// This month for a parent, or null: not loaded, an older server, or a
  /// paused login.
  MonthReport? get month => limited == null ? _month.value : null;

  WhatNow whatNow(TestToTake test) => whatNowForTest(
    test,
    sitting: sittings.statusOf(sittings.idOf(test.id)),
    offline: list.freshness is Offline,
  );

  /// Why the login can open so little now, or null. See [AuthRepository.limited].
  String? get limited => _auth.limited;

  final Map<int, LoadedList<TestReview>> _reviews = {};

  /// A handed-in test, question by question, one copy for every page that shows
  /// it. The pages load it again, because the right answers come later.
  LoadedList<TestReview> review(int testId) => _reviews.putIfAbsent(
    testId,
    () => LoadedList(
      session: _api.session,
      fetch: () => _api.getTestReview(testId),
      onChanged: notifyListeners,
    ),
  );

  @override
  void dispose() {
    list.close();
    _month.close();
    for (final review in _reviews.values) {
      review.close();
    }
    sittings.dispose();
    super.dispose();
  }
}
