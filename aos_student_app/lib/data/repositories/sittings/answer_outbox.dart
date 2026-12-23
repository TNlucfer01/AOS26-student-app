// AOS26: sends what the student does in a test or an exam to the server, in order. Each
// step is kept on the phone first and leaves only once the server has it, so a
// dropped connection or a closed app loses nothing (SD-6).

import 'dart:async';

import '../../../domain/models/running_test.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_exception.dart';
import '../../services/phone_key_storage_service.dart';
import '../../services/unsent_answers_storage_service.dart';

class AnswerOutbox {
  AnswerOutbox({
    required ApiClient apiClient,
    required this._kind,
    required this._sendOne,
    required this._storage,
    required this._phoneKey,
    required this._studentId,
    required this._onChanged,
  }) : _api = apiClient {
    _ready = _storage.read(_kind).then((saved) => _steps.insertAll(0, saved));
  }

  final ApiClient _api;
  final SittingKind _kind;
  final Future<Result<void>> Function(UnsentAnswer step, String phoneKey) _sendOne;
  final UnsentAnswersStorageService _storage;
  final PhoneKeyStorageService _phoneKey;
  final void Function() _onChanged;

  /// Who is logged in now, asked at every send: another child may have logged
  /// in since the last try.
  final int? Function() _studentId;

  static const _tryAgainAfter = Duration(seconds: 10);

  final List<UnsentAnswer> _steps = [];
  late final Future<void> _ready;
  Future<void>? _sending;
  Timer? _tryAgain;
  bool _closed = false;

  /// The last try found no internet, and there is still something to send.
  bool get stuck => _stuck;
  bool _stuck = false;

  /// Brothers and sisters can sit the same exam, so whose it is counts too.
  (int?, int) _mine(int testId) => (_studentId(), testId);

  final Set<(int?, int)> _refused = {};
  final Map<(int?, int), bool> _moved = {};

  /// The server said it was handed in already when an answer arrived.
  bool wasRefused(int testId) => _refused.contains(_mine(testId));

  /// It moved to another phone (SD-11).
  bool hasMoved(int testId) => _moved.containsKey(_mine(testId));

  /// It moved while answers were still on this phone.
  bool lostAnswers(int testId) => _moved[_mine(testId)] ?? false;

  /// It is on this phone again.
  void movedBack(int testId) => _moved.remove(_mine(testId));

  /// The server refuses all of this test's steps from now on. They go at once,
  /// so none is sent after the test moves back.
  Future<void> dropMoved(int testId) async {
    final steps = of(testId);
    _moved[_mine(testId)] = lostAnswers(testId) || steps.any((s) => s.answer != null);
    _steps.removeWhere(steps.contains);
    await _storage.write(_kind, _steps);
  }

  /// Those of the student who is logged in.
  List<UnsentAnswer> of(int testId) {
    final student = _studentId();
    return [..._steps.where((s) => s.studentId == student && s.testId == testId)];
  }

  /// Keeps [step] on the phone. It is sent by the next [send].
  Future<void> add(UnsentAnswer step) async {
    await _ready;
    _steps.add(step);
    await _storage.write(_kind, _steps);
  }

  /// Sends the steps of the student who is logged in. Ends when all are sent
  /// or one can't be; then it tries again by itself.
  Future<void> send() => _sending ??= _send();

  Future<void> _send() async {
    final token = _api.session.token;
    try {
      await _ready;
      final phoneKey = await _phoneKey.key;
      while (!_closed && _api.session.token == token) {
        final student = _studentId();
        final step = _steps.where((s) => s.studentId == student).firstOrNull;
        if (step == null) {
          _setStuck(false);
          return;
        }
        final result = await _sendOne(step, phoneKey);
        // Another child may have logged in while we waited.
        if (_closed || _api.session.token != token) return;
        // Dropped meanwhile, because the test moved: this reply is old news.
        if (!_steps.contains(step)) continue;
        if (result case Failure(:final error) when _mayWorkLater(error)) {
          _tryAgain?.cancel();
          _tryAgain = Timer(_tryAgainAfter, send);
          _setStuck(true);
          return;
        }
        if (result case Failure(error: ApiException(isHandedIn: true))) {
          _refused.add(_mine(step.testId));
        }
        if (result case Failure(error: ApiException(code: ApiErrorCodes.testMoved))) {
          await dropMoved(step.testId);
        }
        _steps.remove(step);
        await _storage.write(_kind, _steps);
        _onChanged();
      }
    } finally {
      _sending = null;
      // A brother or sister logged in meanwhile: now theirs.
      final now = _api.session.token;
      if (!_closed && now != null && now != token) unawaited(send());
    }
  }

  /// False when the server really said no: sending it again can't help.
  static bool _mayWorkLater(Exception error) =>
      error is! ApiException ||
      error.endsLogin ||
      const {
        ApiErrorCodes.offline,
        ApiErrorCodes.serverError,
        ApiErrorCodes.badAnswer,
      }.contains(error.code);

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
