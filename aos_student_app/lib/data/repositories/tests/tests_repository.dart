// AOS26: the student's tests, for Home, the Tests tab and Progress. All read this one
// copy, so they always agree.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/models/running_test.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_marks.dart';
import '../../../domain/models/test_review.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_exception.dart';
import '../../services/api/api_session.dart';
import '../../services/last_loaded_storage_service.dart';
import '../../services/phone_key_storage_service.dart';
import '../../services/unsent_answers_storage_service.dart';
import 'answer_outbox.dart';

class TestsRepository extends ChangeNotifier {
  TestsRepository({
    required ApiClient apiClient,
    required LastLoadedStorageService lastLoaded,
    required UnsentAnswersStorageService unsentAnswers,
    required this._phoneKey,
  }) : _api = apiClient,
       _storage = lastLoaded,
       _session = apiClient.session {
    _outbox = AnswerOutbox(
      apiClient: apiClient,
      storage: unsentAnswers,
      phoneKey: _phoneKey,
      studentId: () => _studentId,
      onChanged: notifyListeners,
    );
  }

  final ApiClient _api;
  final LastLoadedStorageService _storage;
  final ApiSession _session;
  final PhoneKeyStorageService _phoneKey;
  late final AnswerOutbox _outbox;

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
    final sentBefore = _studentId != null;
    await _outbox.send();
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
        if (!sentBefore) unawaited(_outbox.send());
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

  /// The logged-in student's id, or null until the first load.
  int? get _studentId => tests?.student.id;

  /// Answers wait on this phone because there is no internet.
  bool get noInternetForAnswers => _outbox.stuck;

  bool hasUnsent(int testId) => _outbox.of(testId).isNotEmpty;

  /// Hand in was pressed without internet and is still waiting.
  bool handInWaits(int testId) => _outbox.of(testId).any((s) => s.isHandIn);

  /// The server refused an answer: the test was handed in elsewhere.
  bool wasHandedInElsewhere(int testId) => _outbox.refused.contains(testId);

  /// The test was opened on another phone, which holds it now (SD-11). Until
  /// it is opened here again.
  bool onOtherPhone(int testId) => _outbox.moved.containsKey(testId);

  /// It moved while this phone still had answers of it: those are lost.
  bool lostAnswers(int testId) => _outbox.moved[testId] ?? false;

  static const _moved = ApiException(
    status: 409,
    code: ApiErrorCodes.testMoved,
    message: 'This test moved to another phone.',
  );

  /// Starts a test, or opens it again with the answers so far, those waiting
  /// on this phone too. Home then says Continue, also when the app is opened
  /// again without internet. This phone then holds the test. Without
  /// [takeOver] it only asks again for a test it holds already.
  Future<Result<RunningTest>> start(int testId, {required bool takeOver}) async {
    if (hasUnsent(testId)) {
      await _outbox.send();
      // The student hears about the lost answers before the test moves back.
      if (onOtherPhone(testId)) return const Result.failure(_moved);
    }
    // Answers still waiting: ask first if the test is still on this phone.
    final takesOver = takeOver && !hasUnsent(testId);
    final result = await _api.startTest(testId, phoneKey: await _phoneKey.key, takeOver: takesOver);
    if (result is! Ok<RunningTest>) {
      _noteMoved(testId, result);
      return result;
    }
    if (takesOver) {
      _outbox.moved.remove(testId);
      _timesOpened[testId] = (_timesOpened[testId] ?? 0) + 1;
    }
    unawaited(reload());
    return Result.ok(result.value.withUnsent(_outbox.of(testId)));
  }

  /// How often each test was opened here, so a slow hand-in from before it
  /// moved away and back is noticed.
  final Map<int, int> _timesOpened = {};

  void _noteMoved(int testId, Result<Object?> result) {
    if (result case Failure(error: ApiException(code: ApiErrorCodes.testMoved))) {
      unawaited(_outbox.dropMoved(testId));
      notifyListeners();
    }
  }

  /// Keeps one answer on the phone and sends it. No [answer] is a Skip. The
  /// student never waits for the internet.
  Future<void> saveAnswer({
    required int testId,
    required int questionId,
    required num? answer,
    required int timeTakenMs,
    required int secondsLeft,
  }) async {
    final studentId = _studentId;
    if (studentId == null) return; // logged out just now
    await _outbox.add(
      UnsentAnswer(
        studentId: studentId,
        testId: testId,
        questionId: questionId,
        answer: answer,
        timeTakenMs: timeTakenMs,
        secondsLeft: secondsLeft,
      ),
    );
    unawaited(_outbox.send());
  }

  /// Hands a test in, after its answers, and gives its marks. Home and Tests
  /// then load again. Without internet the hand-in waits on the phone, and
  /// this gives null: ask again when [hasUnsent] is false.
  Future<Result<TestMarks?>> handIn(int testId, {required int secondsLeft}) async {
    final unsent = hasUnsent(testId);
    await _outbox.send();
    if (unsent && onOtherPhone(testId)) return const Result.failure(_moved);
    if (!hasUnsent(testId)) {
      final opened = _timesOpened[testId];
      final result = await _api.handIn(
        testId,
        phoneKey: await _phoneKey.key,
        secondsLeft: secondsLeft,
      );
      _noteMoved(testId, result);
      if (result is Ok) unawaited(reload());
      if (result is! Failure<TestMarks> || !_isOffline(result.error)) return result;
      if (_timesOpened[testId] != opened) return result;
    }
    if (_studentId case final id? when !handInWaits(testId)) {
      await _outbox.add(
        UnsentAnswer.handIn(studentId: id, testId: testId, secondsLeft: secondsLeft),
      );
      unawaited(_outbox.send());
    }
    return const Result.ok(null);
  }

  /// A handed-in test, question by question. Asked again each time, because
  /// the right answers come later.
  Future<Result<TestReview>> getReview(int testId) => _api.getTestReview(testId);

  static bool _isOffline(Exception error) =>
      error is ApiException && error.code == ApiErrorCodes.offline;

  bool _disposed = false;

  /// A call may still be on its way when the app closes.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _outbox.close();
    super.dispose();
  }
}
