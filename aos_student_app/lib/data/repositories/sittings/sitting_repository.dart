// AOS26: sitting a test or an exam: start, answers that wait on the phone, which
// phone holds it, and handing in. The lists of tests and of Competitions each
// have one of these, with their own SittingServer. "Test" in the names here is
// either of them.

import 'dart:async';

import '../../../domain/models/app_error.dart';
import '../../../domain/models/handed_in.dart';
import '../../../domain/models/running_test.dart';
import '../../../domain/models/sitting_status.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/quiet_notifier.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/phone_key_storage_service.dart';
import '../../services/unsent_answers_storage_service.dart';
import '../auth/auth_repository.dart';
import 'answer_outbox.dart';
import 'sitting_server.dart';

class SittingRepository extends QuietNotifier {
  SittingRepository({
    required ApiClient apiClient,
    required this._server,
    required UnsentAnswersStorageService unsentAnswers,
    required this._phoneKey,
    required this._auth,
  }) {
    _outbox = AnswerOutbox(
      apiClient: apiClient,
      kind: kind,
      sendOne: (step, phoneKey) async {
        if (!step.isHandIn) return _server.answer(step, phoneKey: phoneKey);
        final result = await _server.handIn(
          step.testId,
          phoneKey: phoneKey,
          secondsLeft: step.secondsLeft,
        );
        if (result is Ok) onListChanged();
        return result;
      },
      storage: unsentAnswers,
      phoneKey: _phoneKey,
      studentId: () => _auth.student?.id,
      onChanged: notifyListeners,
    );
  }

  final SittingServer _server;
  final PhoneKeyStorageService _phoneKey;
  final AuthRepository _auth;
  late final AnswerOutbox _outbox;

  SittingKind get kind => _server.kind;

  /// Set by the list this belongs to: a start or a hand-in changed it on the
  /// server.
  void Function() onListChanged = () {};

  SittingStatus statusOf(int testId) => _outbox.statusOf(testId);

  /// Sends what waits on the phone, as far as it can.
  Future<void> sendUnsent() => _outbox.send();

  /// Pages that sit a test say here whether its time runs.
  final Set<bool Function()> _pages = {};
  void pageOpened(bool Function() running) => _pages.add(running);
  void pageClosed(bool Function() running) => _pages.remove(running);

  /// The student is on a sum now.
  bool get answering => _pages.any((running) => running());

  bool _hasUnsent(int testId) => _outbox.of(testId).isNotEmpty;

  /// Starts a test, or opens it again with the answers so far, those waiting
  /// on this phone too. Home then says Continue, also when the app is opened
  /// again without internet. This phone then holds the test. Without
  /// [takeOver] it only asks again for a test it holds already.
  Future<Result<RunningTest>> start(int testId, {required bool takeOver}) async {
    if (_hasUnsent(testId)) {
      await _outbox.send();
      // The student hears about the lost answers before the test moves back.
      if (statusOf(testId) is OnOtherPhone) return const Result.failure(TestMoved());
    }
    // Answers still waiting: ask first if the test is still on this phone.
    final takesOver = takeOver && !_hasUnsent(testId);
    final result = await _server.start(testId, phoneKey: await _phoneKey.key, takeOver: takesOver);
    if (result is! Ok<RunningTest>) {
      _noteMoved(testId, result);
      return result;
    }
    if (takesOver) {
      _outbox.movedBack(testId);
      _timesOpened[testId] = (_timesOpened[testId] ?? 0) + 1;
    }
    onListChanged();
    return Result.ok(result.value.withUnsent(_outbox.of(testId)));
  }

  /// How often each test was opened here, so a slow hand-in from before it
  /// moved away and back is noticed.
  final Map<int, int> _timesOpened = {};

  void _noteMoved(int testId, Result<Object?> result) {
    if (result case Failure(error: TestMoved())) {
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
    final studentId = _auth.student?.id;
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

  /// Hands it in, after its answers. Without internet the hand-in waits on the
  /// phone, and this gives null: ask again when [statusOf] says it was sent.
  Future<Result<HandedIn?>> handIn(int testId, {required int secondsLeft}) async {
    final unsent = _hasUnsent(testId);
    await _outbox.send();
    if (unsent && statusOf(testId) is OnOtherPhone) return const Result.failure(TestMoved());
    if (!_hasUnsent(testId)) {
      final opened = _timesOpened[testId];
      final result = await _server.handIn(
        testId,
        phoneKey: await _phoneKey.key,
        secondsLeft: secondsLeft,
      );
      _noteMoved(testId, result);
      if (result is Ok) onListChanged();
      if (result is! Failure<HandedIn> || result.error is! NoInternet) return result;
      if (_timesOpened[testId] != opened) return result;
    }
    if (_auth.student?.id case final id? when statusOf(testId) is! HandInWaits) {
      await _outbox.add(
        UnsentAnswer.handIn(studentId: id, testId: testId, secondsLeft: secondsLeft),
      );
      notifyListeners(); // it can't be opened again
      unawaited(_outbox.send());
    }
    return const Result.ok(null);
  }

  @override
  void dispose() {
    _outbox.close();
    super.dispose();
  }
}
