// AOS26: Sittings: start, answers that wait on the phone, which phone holds it,
// and handing in. The lists of tests and of Competitions each have one of
// these, with their own SittingServer.

import 'dart:async';

import '../../../domain/models/app_error.dart';
import '../../../domain/models/running_test.dart';
import '../../../domain/models/sitting_id.dart';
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
      session: apiClient.session,
      server: _server,
      storage: unsentAnswers,
      phoneKey: _phoneKey,
      studentId: () => _auth.student?.id,
      onChanged: notifyListeners,
      onHandedIn: () => onListChanged(),
    );
  }

  final SittingServer _server;
  final PhoneKeyStorageService _phoneKey;
  final AuthRepository _auth;
  late final AnswerOutbox _outbox;

  SittingKind get kind => _server.kind;

  /// Set by the list this belongs to, which then loads again: a start or a
  /// hand-in changed it on the server, or a page that sits one closed.
  void Function() onListChanged = () {};

  /// The Sitting of [paperId] by the student who is logged in now. After Log
  /// out it is nobody's: no student has id 0.
  SittingId idOf(int paperId) => (studentId: _auth.student?.id ?? 0, paperId: paperId);

  SittingStatus statusOf(SittingId sitting) => _outbox.statusOf(sitting);

  /// How many answers of [sitting] arrived too late to count.
  int lateAnswers(SittingId sitting) => _outbox.lateAnswers(sitting);

  /// Sends what waits on the phone, as far as it can.
  Future<void> sendUnsent() => _outbox.send();

  /// Pages that sit a test say here whether its time runs.
  final Set<bool Function()> _pages = {};
  void pageOpened(bool Function() running) => _pages.add(running);
  void pageClosed(bool Function() running) {
    _pages.remove(running);
    onListChanged();
  }

  /// The student is on a sum now.
  bool get answering => _pages.any((running) => running());

  /// Starts [sitting], or opens it again with the answers so far, those waiting
  /// on this phone too. Home then says Continue, also when the app is opened
  /// again without internet. This phone then holds it. Without [takeOver] it
  /// only asks again for one it holds already.
  Future<Result<RunningTest>> start(SittingId sitting, {required bool takeOver}) async {
    final unsent = _outbox.of(sitting);
    if (unsent.isNotEmpty && !unsent.any((s) => s.isHandIn)) {
      await _outbox.send();
      // The student hears about the lost answers before the test moves back.
      if (statusOf(sitting) is OnOtherPhone) return const Result.failure(TestMoved());
    }
    // Answers still waiting: ask first if the test is still on this phone.
    final takesOver = takeOver && _outbox.of(sitting).isEmpty;
    final phoneKey = await _phoneKey.key;
    // Another child logged in meanwhile: this must not start theirs.
    if (sitting != idOf(sitting.paperId)) {
      return const Result.failure(LoginEnded('This login has ended.'));
    }
    final result = await _server.start(sitting.paperId, phoneKey: phoneKey, takeOver: takesOver);
    switch (result) {
      case Ok(:final value):
        if (takesOver) _outbox.movedBack(sitting);
        onListChanged();
        return Result.ok(value.withUnsent(_outbox.of(sitting)));
      case Failure(:final error):
        if (error is TestMoved) unawaited(_outbox.dropMoved(sitting));
        return result;
    }
  }

  /// Keeps one answer on the phone and sends it. No [answer] is a Skip. The
  /// student never waits for the internet.
  Future<void> saveAnswer(
    SittingId sitting, {
    required int questionId,
    required num? answer,
    required int timeTakenMs,
    required int secondsLeft,
  }) async {
    await _outbox.add(
      UnsentAnswer(
        sitting: sitting,
        questionId: questionId,
        answer: answer,
        timeTakenMs: timeTakenMs,
        secondsLeft: secondsLeft,
      ),
    );
    unawaited(_outbox.send());
  }

  /// Hands it in, after its answers. It fails only when the server says no.
  /// Then [statusOf] says whether it arrived, with the marks, or waits.
  Future<Result<void>> handIn(SittingId sitting, {required int secondsLeft}) =>
      _outbox.handIn(sitting, secondsLeft: secondsLeft);

  @override
  void dispose() {
    _outbox.close();
    super.dispose();
  }
}
