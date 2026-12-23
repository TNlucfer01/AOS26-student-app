// AOS26: the student's tests, for Home and the Tests tab. Both read this one
// copy, so they always agree.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/models/running_test.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_marks.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_session.dart';
import '../../services/last_loaded_storage_service.dart';

class TestsRepository extends ChangeNotifier {
  TestsRepository({required ApiClient apiClient, required LastLoadedStorageService lastLoaded})
    : _api = apiClient,
      _storage = lastLoaded,
      _session = apiClient.session;

  final ApiClient _api;
  final LastLoadedStorageService _storage;
  final ApiSession _session;

  LastLoaded? _last;
  Exception? _problem;

  /// The login [_last] and [_problem] belong to. After Log out they are
  /// another child's, so nobody gets them.
  String? _owner;
  bool get _mine => _owner != null && _owner == _session.token;

  StudentTests? get tests => _mine ? _last?.tests : null;

  /// When [tests] came from the server.
  DateTime? get loadedAt => _mine ? _last?.at : null;

  /// Why the last load failed, or null if it worked.
  Exception? get problem => _mine ? _problem : null;

  /// The server has been asked and hasn't answered yet.
  bool get refreshing => _mine && _refreshing;
  bool _refreshing = false;

  Future<Result<void>>? _loading;
  String? _loadingFor;

  /// Asks the server. Home and Tests may both ask at once: one call answers both.
  Future<Result<void>> load() {
    final token = _session.token;
    if (token == null) return Future.value(const Result.ok(null));
    final running = _loading;
    if (running != null && _loadingFor == token) return running;
    _loadingFor = token;
    late final Future<Result<void>> mine;
    mine = _load(token).whenComplete(() {
      if (identical(_loading, mine)) _loading = null;
    });
    return _loading = mine;
  }

  Future<Result<void>> _load(String token) async {
    if (_owner != token) {
      // Just opened or just logged in: show the phone's own copy meanwhile.
      final saved = await _storage.read(token);
      if (_session.token != token) return const Result.ok(null);
      _owner = token;
      _last = saved;
      _problem = null;
    }
    _refreshing = true;
    notifyListeners();
    final result = await _api.getTests();
    // The child logged out while we waited: drop the answer.
    if (_session.token != token) return const Result.ok(null);
    _refreshing = false;
    switch (result) {
      case Ok(:final value):
        final last = LastLoaded(tests: value, at: DateTime.now());
        _last = last;
        _problem = null;
        notifyListeners();
        await _storage.write(token, last);
        return const Result.ok(null);
      case Failure(:final error):
        _problem = error;
        notifyListeners();
        return Result.failure(error);
    }
  }

  /// Loads after something changed. A load already on its way may have left
  /// before the change, so it goes after that one.
  Future<void> reload() async {
    await _loading;
    await load();
  }

  /// Starts a test, or opens it again with the answers so far. Home then says
  /// Continue, also when the app is opened again without internet.
  Future<Result<RunningTest>> start(int testId) async {
    final result = await _api.startTest(testId);
    if (result is Ok) unawaited(reload());
    return result;
  }

  /// Saves one answer. No [answer] is a Skip.
  Future<Result<void>> saveAnswer({
    required int testId,
    required int questionId,
    required num? answer,
    required int timeTakenMs,
  }) => _api.saveAnswer(
    testId: testId,
    questionId: questionId,
    answer: answer,
    timeTakenMs: timeTakenMs,
  );

  /// Hands a test in and gives its marks. Home and Tests then load again.
  Future<Result<TestMarks>> handIn(int testId) async {
    final result = await _api.handIn(testId);
    if (result is Ok) unawaited(reload());
    return result;
  }
}
