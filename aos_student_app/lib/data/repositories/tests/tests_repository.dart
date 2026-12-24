// AOS26: the student's tests, for Home, the Tests tab and Progress. All read this one
// copy, so they always agree.

import 'dart:async';

import '../../../domain/models/freshness.dart';
import '../../../domain/models/handed_in.dart';
import '../../../domain/models/running_test.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_review.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/last_loaded_storage_service.dart';
import '../auth/auth_repository.dart';
import '../loaded_list.dart';
import '../sittings/sitting_repository.dart';

class TestsRepository extends SittingRepository {
  TestsRepository({
    required super.apiClient,
    required LastLoadedStorageService lastLoaded,
    required super.unsentAnswers,
    required super.phoneKey,
    required super.auth,
  }) : _api = apiClient,
       _storage = lastLoaded,
       _auth = auth;

  final ApiClient _api;
  final LastLoadedStorageService _storage;
  final AuthRepository _auth;

  late final LoadedList<StudentTests> _list = LoadedList(
    session: _api.session,
    // Just opened or just logged in: show the phone's own copy meanwhile.
    onNewLogin: (token) async => switch (await _storage.read(token)) {
      final saved? => (value: saved.tests, at: saved.at),
      null => null,
    },
    fetch: () async {
      await sendUnsent(); // first, so the list counts them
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

  Freshness get freshness => _list.freshness;

  /// The server has been asked and hasn't answered yet.
  bool get refreshing => _list.refreshing;

  Future<Result<void>> load() => _list.load();

  @override
  Future<void> reload() => _list.reload();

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

  @override
  void dispose() {
    _list.close();
    super.dispose();
  }
}
