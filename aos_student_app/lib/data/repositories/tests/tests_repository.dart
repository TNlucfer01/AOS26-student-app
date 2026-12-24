// AOS26: the student's tests, for Home, the Tests tab and Progress. All read this one
// copy, so they always agree.

import 'dart:async';

import '../../../domain/models/freshness.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_review.dart';
import '../../../domain/models/what_now.dart';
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
    sittings.onListChanged = reload;
  }

  final ApiClient _api;
  final LastLoadedStorageService _storage;
  final AuthRepository _auth;

  /// Taking one of them. It ends with this list.
  final SittingRepository sittings;

  late final LoadedList<StudentTests> _list = LoadedList(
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
        _auth.updateStudent(value.student);
        unawaited(
          _storage.write(_api.session.token!, LastLoaded(tests: value, at: _list.loadedAt!)),
        );
      }
    },
    onChanged: notifyListeners,
  );

  StudentTests? get tests => _list.value;

  /// When [tests] came from the server.
  DateTime? get loadedAt => _list.loadedAt;

  WhatNow whatNow(TestToTake test) =>
      whatNowForTest(test, sitting: sittings.statusOf(test.id), offline: freshness is Offline);

  Freshness get freshness => _list.freshness;

  /// The server has been asked and hasn't answered yet.
  bool get refreshing => _list.refreshing;

  Future<Result<void>> load() => _list.load();

  Future<void> reload() => _list.reload();

  /// A handed-in test, question by question. Asked again each time, because
  /// the right answers come later.
  Future<Result<TestReview>> getReview(int testId) => _api.getTestReview(testId);

  @override
  void dispose() {
    _list.close();
    sittings.dispose();
    super.dispose();
  }
}
