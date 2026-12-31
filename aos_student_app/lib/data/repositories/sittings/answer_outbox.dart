// AOS26: sends what the student does in a Sitting to the server, in order. Each
// step is kept on the phone first and leaves only once the server has it, so a
// dropped connection or a closed app loses nothing (SD-6). Answers that wait go
// together in one request, and a hand-in goes after them: one at a time, a fast
// student waited a minute for the marks (#58).

import 'dart:async';

import '../../../domain/models/app_error.dart';
import '../../../domain/models/handed_in.dart';
import '../../../domain/models/sitting_id.dart';
import '../../../domain/models/sitting_status.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/result.dart';
import '../../services/api/api_session.dart';
import '../../services/phone_key_storage_service.dart';
import '../../services/unsent_answers_storage_service.dart';
import 'sitting_server.dart';

class AnswerOutbox {
  AnswerOutbox({
    required this._session,
    required this._server,
    required this._storage,
    required this._phoneKey,
    required this._studentId,
    required this._onChanged,
    required this._onHandedIn,
  }) {
    _ready = _storage.read(_server.kind).then((saved) {
      _steps.insertAll(0, saved);
      _read = true;
      _onChanged();
    });
  }

  final ApiSession _session;
  final SittingServer _server;
  final UnsentAnswersStorageService _storage;
  final PhoneKeyStorageService _phoneKey;
  final void Function() _onChanged;

  /// The server has a hand-in now.
  final void Function() _onHandedIn;

  /// Who is logged in now, asked at every send: another child may have logged
  /// in since the last try.
  final int? Function() _studentId;

  static const _tryAgainAfter = Duration(seconds: 10);

  final List<UnsentAnswer> _steps = [];
  late final Future<void> _ready;
  bool _read = false;
  Future<void>? _sending;
  Timer? _tryAgain;
  bool _closed = false;

  /// The last try found no internet, and there is still something to send.
  bool _stuck = false;

  final Set<SittingId> _refused = {};

  /// How many answers the server refused because the Sitting was over.
  final Map<SittingId, int> _late = {};
  final Map<SittingId, bool> _moved = {};
  final Map<SittingId, HandedIn> _handedIn = {};

  /// Why the server said no to a hand-in, for the one who pressed it.
  final Map<SittingId, AppError> _handInRefused = {};

  /// What counts most comes first: handed in is for good, and a hand-in that
  /// waits is newer than the move to another phone, which drops them all.
  SittingStatus statusOf(SittingId sitting) {
    if (!_read) return const NotReadYet();
    if (_handedIn[sitting] case final answer?) return HandedInHere(answer);
    final steps = of(sitting);
    if (steps.any((s) => s.isHandIn)) return HandInWaits(noInternet: _stuck);
    if (_moved[sitting] case final lost?) return OnOtherPhone(lostAnswers: lost);
    if (_refused.contains(sitting)) return const HandedInElsewhere();
    return steps.isEmpty ? const AllSent() : AnswersWait(noInternet: _stuck);
  }

  /// How many answers of [sitting] arrived too late to count.
  int lateAnswers(SittingId sitting) => _late[sitting] ?? 0;

  /// It is on this phone again.
  void movedBack(SittingId sitting) => _moved.remove(sitting);

  /// The server refuses all steps of [sitting] from now on. They go at once,
  /// so none is sent after it moves back.
  Future<void> dropMoved(SittingId sitting) async {
    final steps = of(sitting);
    _moved[sitting] = (_moved[sitting] ?? false) || steps.any((s) => s.answer != null);
    _steps.removeWhere(steps.contains);
    _onChanged();
    await _write();
  }

  List<UnsentAnswer> of(SittingId sitting) => [..._steps.where((s) => s.sitting == sitting)];

  Future<void> _write() => _storage.write(_server.kind, _steps);

  /// Keeps [step] on the phone. It is sent by the next [send].
  Future<void> add(UnsentAnswer step) async {
    await _ready;
    _steps.add(step);
    await _write();
  }

  /// Hands [sitting] in, after its answers. It fails only when the server says
  /// no; otherwise [statusOf] says whether it arrived or still waits.
  Future<Result<void>> handIn(SittingId sitting, {required int secondsLeft}) async {
    await _ready;
    _handInRefused.remove(sitting); // from an earlier try
    if (!of(sitting).any((s) => s.isHandIn)) {
      await add(UnsentAnswer.handIn(sitting: sitting, secondsLeft: secondsLeft));
    }
    await send();
    return switch (_handInRefused.remove(sitting)) {
      final refused? => Result.failure(refused),
      null => const Result.ok(null),
    };
  }

  /// Sends the steps of the student who is logged in. Ends when all are sent
  /// or the rest can't be now; then it tries again by itself.
  Future<void> send() => _sending ??= _send();

  Future<void> _send() async {
    final token = _session.token;
    // Refused for now, or for a reason this app doesn't know: kept for the next
    // try, and the student's other Sittings go on.
    final held = <SittingId>{};
    try {
      await _ready;
      final phoneKey = await _phoneKey.key;
      while (!_closed && _session.token == token) {
        final student = _studentId();
        final step = _steps
            .where((s) => s.sitting.studentId == student && !held.contains(s.sitting))
            .firstOrNull;
        if (step == null) {
          if (held.isNotEmpty) _tryLater();
          _setStuck(false);
          return;
        }
        final answers = [
          ...of(step.sitting).takeWhile((s) => !s.isHandIn).take(SittingServer.maxAnswers),
        ];
        final Result<Object?> result = step.isHandIn
            ? await _server.handIn(step, phoneKey: phoneKey)
            : await _server.answers(answers, phoneKey: phoneKey);
        // Another child may have logged in while we waited.
        if (_closed || _session.token != token) return;
        // Dropped meanwhile, because it moved: this reply is old news.
        if (!_steps.contains(step)) continue;
        final done = {step, ...answers};
        switch (result) {
          case Ok(:final value):
            if (value is HandedIn) _handedIn[step.sitting] = value;
            if (value is List<AppError?>) {
              for (final (i, error) in value.indexed) {
                if (error is TestOver) _tooLate(step.sitting, 1);
                if (error != null && !_forGood(error)) {
                  done.remove(answers[i]);
                  held.add(step.sitting);
                }
              }
            }
          case Failure(:final error):
            if (_mayWorkLater(error)) {
              _tryLater();
              _setStuck(true);
              return;
            }
            if (error is TestMoved) {
              await dropMoved(step.sitting);
            } else if (step.isHandIn) {
              _handInRefused[step.sitting] = error;
            } else if (error is TestOver) {
              _tooLate(step.sitting, answers.length);
            } else if (!_forGood(error)) {
              held.add(step.sitting);
              continue;
            }
        }
        _steps.removeWhere(done.contains);
        await _write();
        _onChanged();
        if (step.isHandIn && result is Ok) _onHandedIn();
      }
    } finally {
      _sending = null;
      // A brother or sister logged in meanwhile: now theirs.
      final now = _session.token;
      if (!_closed && now != null && now != token) unawaited(send());
    }
  }

  void _tooLate(SittingId sitting, int answers) {
    _refused.add(sitting);
    _late[sitting] = lateAnswers(sitting) + answers;
  }

  void _tryLater() {
    _tryAgain?.cancel();
    _tryAgain = Timer(_tryAgainAfter, send);
  }

  /// The server says no to this answer, and will every time.
  static bool _forGood(AppError error) => switch (error) {
    WrongField() || TestMoved() || TestOver() => true,
    Refused(:final forGood) => forGood,
    _ => false,
  };

  /// Nothing can be sent now: no internet, or the server or the login fails.
  static bool _mayWorkLater(AppError error) => switch (error) {
    NoInternet() || ServerTrouble() || LoginEnded() || Unexpected() => true,
    ShutForNow() ||
    WrongLogin() ||
    LoginLocked() ||
    WrongField() ||
    TestMoved() ||
    TestOver() ||
    CantOpenLink() ||
    Refused() => false,
  };

  void _setStuck(bool stuck) {
    if (_stuck == stuck) return;
    _stuck = stuck;
    _onChanged();
  }

  void close() {
    _closed = true;
    _tryAgain?.cancel();
  }
}
