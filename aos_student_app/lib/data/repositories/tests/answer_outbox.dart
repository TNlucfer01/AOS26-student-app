// AOS26: sends what the student does in a test to the server, in order. Each
// step is kept on the phone first and leaves only once the server has it, so a
// dropped connection or a closed app loses nothing (SD-6).

import 'dart:async';

import '../../../domain/models/unsent_answer.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_exception.dart';
import '../../services/unsent_answers_storage_service.dart';

class AnswerOutbox {
  AnswerOutbox({
    required ApiClient apiClient,
    required this._storage,
    required this._studentId,
    required this._onChanged,
  }) : _api = apiClient {
    _ready = _storage.read().then((saved) => _steps.insertAll(0, saved));
  }

  final ApiClient _api;
  final UnsentAnswersStorageService _storage;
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

  /// Tests the server said were handed in already when an answer arrived.
  final Set<int> refused = {};

  List<UnsentAnswer> of(int testId) => [..._steps.where((s) => s.testId == testId)];

  /// Keeps [step] on the phone. It is sent by the next [send].
  Future<void> add(UnsentAnswer step) async {
    await _ready;
    _steps.add(step);
    await _storage.write(_steps);
  }

  /// Sends the steps of the student who is logged in. Ends when all are sent
  /// or one can't be; then it tries again by itself.
  Future<void> send() => _sending ??= _send();

  Future<void> _send() async {
    final token = _api.session.token;
    try {
      await _ready;
      while (!_closed && _api.session.token == token) {
        final student = _studentId();
        final step = _steps.where((s) => s.studentId == student).firstOrNull;
        if (step == null) {
          _setStuck(false);
          return;
        }
        final result = await _sendOne(step);
        // Another child may have logged in while we waited.
        if (_closed || _api.session.token != token) return;
        if (result case Failure(:final error) when _mayWorkLater(error)) {
          _tryAgain?.cancel();
          _tryAgain = Timer(_tryAgainAfter, send);
          _setStuck(true);
          return;
        }
        if (result case Failure(error: ApiException(code: ApiErrorCodes.alreadyHandedIn))) {
          refused.add(step.testId);
        }
        _steps.remove(step);
        await _storage.write(_steps);
        _onChanged();
      }
    } finally {
      _sending = null;
    }
  }

  Future<Result<void>> _sendOne(UnsentAnswer step) => step.isHandIn
      ? _api.handIn(step.testId, secondsLeft: step.secondsLeft)
      : _api.saveAnswer(
          testId: step.testId,
          questionId: step.questionId!,
          answer: step.answer,
          timeTakenMs: step.timeTakenMs,
          secondsLeft: step.secondsLeft,
        );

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
