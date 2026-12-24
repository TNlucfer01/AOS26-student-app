// AOS26: what a running test and a running exam share: start, answers that wait
// on the phone, which phone holds it, and handing in. TestsRepository and
// CompetitionsRepository each add their own calls to the server. "Test" in the
// names here is either of them.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../domain/models/handed_in.dart';
import '../../../domain/models/running_test.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_exception.dart';
import '../../services/phone_key_storage_service.dart';
import '../../services/unsent_answers_storage_service.dart';
import '../auth/auth_repository.dart';
import 'answer_outbox.dart';

abstract class SittingRepository extends ChangeNotifier {
  SittingRepository({
    required ApiClient apiClient,
    required UnsentAnswersStorageService unsentAnswers,
    required this._phoneKey,
    required this._auth,
  }) {
    _outbox = AnswerOutbox(
      apiClient: apiClient,
      kind: kind,
      sendOne: (step, phoneKey) async {
        if (!step.isHandIn) return sendAnswer(step, phoneKey);
        final result = await sendHandIn(
          step.testId,
          phoneKey: phoneKey,
          secondsLeft: step.secondsLeft,
        );
        if (result is Ok) unawaited(reload());
        return result;
      },
      storage: unsentAnswers,
      phoneKey: _phoneKey,
      studentId: () => studentId,
      onChanged: notifyListeners,
    );
  }

  final PhoneKeyStorageService _phoneKey;
  final AuthRepository _auth;
  late final AnswerOutbox _outbox;

  SittingKind get kind;

  /// The logged-in student, or null when it isn't known.
  int? get studentId => _auth.student?.id;

  @protected
  Future<Result<RunningTest>> sendStart(int id, {required String phoneKey, required bool takeOver});

  @protected
  Future<Result<void>> sendAnswer(UnsentAnswer step, String phoneKey);

  @protected
  Future<Result<HandedIn>> sendHandIn(int id, {required String phoneKey, required int secondsLeft});

  /// Loads the list again after something changed.
  Future<void> reload();

  @protected
  Future<void> sendUnsent() => _outbox.send();

  /// Answers wait on this phone because there is no internet.
  bool get noInternetForAnswers => _outbox.stuck;

  bool hasUnsent(int testId) => _outbox.of(testId).isNotEmpty;

  /// Hand in was pressed without internet and is still waiting.
  bool handInWaits(int testId) => _outbox.of(testId).any((s) => s.isHandIn);

  /// The server refused an answer: the test was handed in elsewhere.
  bool wasHandedInElsewhere(int testId) => _outbox.wasRefused(testId);

  /// The test was opened on another phone, which holds it now (SD-11). Until
  /// it is opened here again.
  bool onOtherPhone(int testId) => _outbox.hasMoved(testId);

  /// It moved while this phone still had answers of it: those are lost.
  bool lostAnswers(int testId) => _outbox.lostAnswers(testId);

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
    final result = await sendStart(testId, phoneKey: await _phoneKey.key, takeOver: takesOver);
    if (result is! Ok<RunningTest>) {
      _noteMoved(testId, result);
      return result;
    }
    if (takesOver) {
      _outbox.movedBack(testId);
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
    final studentId = this.studentId;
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

  /// Hands it in, after its answers. The lists then load again. Without internet the hand-in waits on the phone, and
  /// this gives null: ask again when [hasUnsent] is false.
  Future<Result<HandedIn?>> handIn(int testId, {required int secondsLeft}) async {
    final unsent = hasUnsent(testId);
    await _outbox.send();
    if (unsent && onOtherPhone(testId)) return const Result.failure(_moved);
    if (!hasUnsent(testId)) {
      final opened = _timesOpened[testId];
      final result = await sendHandIn(
        testId,
        phoneKey: await _phoneKey.key,
        secondsLeft: secondsLeft,
      );
      _noteMoved(testId, result);
      if (result is Ok) unawaited(reload());
      if (result is! Failure<HandedIn> || !_isOffline(result.error)) return result;
      if (_timesOpened[testId] != opened) return result;
    }
    if (studentId case final id? when !handInWaits(testId)) {
      await _outbox.add(
        UnsentAnswer.handIn(studentId: id, testId: testId, secondsLeft: secondsLeft),
      );
      notifyListeners(); // it can't be opened again
      unawaited(_outbox.send());
    }
    return const Result.ok(null);
  }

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
