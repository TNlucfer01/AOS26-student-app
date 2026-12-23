// AOS26: the student's tests, for Home, the Tests tab and Progress. All read this one
// copy, so they always agree.

import 'dart:async';

import '../../../domain/models/handed_in.dart';
import '../../../domain/models/running_test.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_review.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/one_load.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_session.dart';
import '../../services/last_loaded_storage_service.dart';
import '../sittings/sitting_repository.dart';

class TestsRepository extends SittingRepository {
  TestsRepository({
    required super.apiClient,
    required LastLoadedStorageService lastLoaded,
    required super.unsentAnswers,
    required super.phoneKey,
  }) : _api = apiClient,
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

  final _loading = OneLoad();

  /// Asks the server. Home and Tests may both ask at once: one call answers both.
  Future<Result<void>> load() {
    final token = _session.token;
    if (token == null) return Future.value(const Result.ok(null));
    return _loading.run(token, _load);
  }

  Future<Result<void>> _load(String token) async {
    await null; // the page that asks may still be being built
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
    // First, so the list counts them.
    final sentBefore = studentId != null;
    await sendUnsent();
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
        // Just logged in: only now do we know whose answers to send.
        if (!sentBefore) unawaited(sendUnsent());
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
  @override
  Future<void> reload() async {
    await _loading.running;
    await load();
  }

  /// The logged-in student's id, or null until the first load.
  @override
  int? get studentId => tests?.student.id;

  @override
  SittingKind get kind => SittingKind.test;

  @override
  Future<Result<RunningTest>> sendStart(
    int id, {
    required String phoneKey,
    required bool takeOver,
  }) => _api.startTest(id, phoneKey: phoneKey, takeOver: takeOver);

  @override
  Future<Result<void>> sendAnswer(UnsentAnswer step, String phoneKey) => _api.saveAnswer(
    phoneKey: phoneKey,
    testId: step.testId,
    questionId: step.questionId!,
    answer: step.answer,
    timeTakenMs: step.timeTakenMs,
    secondsLeft: step.secondsLeft,
  );

  @override
  Future<Result<HandedIn>> sendHandIn(
    int id, {
    required String phoneKey,
    required int secondsLeft,
  }) async => switch (await _api.handIn(id, phoneKey: phoneKey, secondsLeft: secondsLeft)) {
    Ok(:final value) => Result.ok(HandedIn(timeUp: value.timeUp, marks: value)),
    Failure(:final error) => Result.failure(error),
  };

  /// A handed-in test, question by question. Asked again each time, because
  /// the right answers come later.
  Future<Result<TestReview>> getReview(int testId) => _api.getTestReview(testId);
}
