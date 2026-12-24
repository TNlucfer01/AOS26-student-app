// AOS26: the server's calls for a Sitting. A test and an exam have their own
// addresses, keys and answers; SittingRepository treats both the same.

import '../../../domain/models/handed_in.dart';
import '../../../domain/models/running_test.dart';
import '../../../domain/models/test_marks.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';

abstract interface class SittingServer {
  SittingKind get kind;

  /// Again gives the same paper back. [phoneKey] then holds it. Without
  /// [takeOver] it must hold it already.
  Future<Result<RunningTest>> start(int id, {required String phoneKey, required bool takeOver});

  Future<Result<void>> answer(UnsentAnswer step, {required String phoneKey});

  /// Again gives the same answer back.
  Future<Result<HandedIn>> handIn(UnsentAnswer step, {required String phoneKey});
}

/// While a student sits, the server is awake, and the outbox sends again.
const _timeout = Duration(seconds: 15);

/// Only our server says ok. A Wi-Fi login page must not count as saved.
bool _ok(Map<String, dynamic> json) => json['ok'] as bool;

class TestsOnServer implements SittingServer {
  TestsOnServer(this._api);

  final ApiClient _api;

  @override
  SittingKind get kind => SittingKind.test;

  @override
  Future<Result<RunningTest>> start(int id, {required String phoneKey, required bool takeOver}) =>
      _api.post('/tests/$id/start', {
        'phoneKey': phoneKey,
        'takeOver': takeOver,
      }, RunningTest.fromJson);

  @override
  Future<Result<void>> answer(UnsentAnswer step, {required String phoneKey}) => _api.put(
    '/tests/${step.sitting.paperId}/answers/${step.questionId}',
    {
      'phoneKey': phoneKey,
      'answer': step.answer,
      'timeTakenMs': step.timeTakenMs,
      'secondsLeft': step.secondsLeft,
    },
    _ok,
    timeout: _timeout,
  );

  @override
  Future<Result<HandedIn>> handIn(UnsentAnswer step, {required String phoneKey}) => _api.post(
    '/tests/${step.sitting.paperId}/hand-in',
    {'phoneKey': phoneKey, 'secondsLeft': step.secondsLeft},
    (json) {
      final marks = TestMarks.fromJson(json['marks'] as Map<String, dynamic>);
      return HandedIn(timeUp: marks.timeUp, marks: marks);
    },
    timeout: _timeout,
  );
}

class ExamsOnServer implements SittingServer {
  ExamsOnServer(this._api);

  final ApiClient _api;

  @override
  SittingKind get kind => SittingKind.exam;

  @override
  Future<Result<RunningTest>> start(int id, {required String phoneKey, required bool takeOver}) =>
      _api.post('/competitions/$id/start', {
        'phoneKey': phoneKey,
        'takeOver': takeOver,
      }, RunningTest.fromJson);

  /// It counts by when it arrives (SD-6), so the time left isn't sent.
  @override
  Future<Result<void>> answer(UnsentAnswer step, {required String phoneKey}) => _api.post(
    '/competitions/${step.sitting.paperId}/answer',
    {
      'phoneKey': phoneKey,
      'paperId': step.questionId,
      'answerGiven': step.answer,
      'timeTakenMs': step.timeTakenMs,
    },
    _ok,
    timeout: _timeout,
  );

  @override
  Future<Result<HandedIn>> handIn(UnsentAnswer step, {required String phoneKey}) => _api.post(
    '/competitions/${step.sitting.paperId}/submit',
    {'phoneKey': phoneKey},
    (json) => HandedIn(timeUp: json['timeUp'] as bool, marks: null),
    timeout: _timeout,
  );
}
