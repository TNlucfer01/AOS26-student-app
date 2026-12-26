// AOS26: the server's calls for a Sitting. A test and an exam have their own
// addresses, keys and answers; SittingRepository treats both the same.

import '../../../domain/models/app_error.dart';
import '../../../domain/models/handed_in.dart';
import '../../../domain/models/running_test.dart';
import '../../../domain/models/test_marks.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_errors.dart';

abstract interface class SittingServer {
  SittingKind get kind;

  /// Again gives the same paper back. [phoneKey] then holds it. Without
  /// [takeOver] it must hold it already.
  Future<Result<RunningTest>> start(int id, {required String phoneKey, required bool takeOver});

  /// The most answers in one request. The server refuses more.
  static const maxAnswers = 100;

  /// Sends the answers of one Sitting together, in order. For each one it says
  /// why the server refused it, or null when it is saved.
  Future<Result<List<AppError?>>> answers(List<UnsentAnswer> steps, {required String phoneKey});

  /// Again gives the same answer back.
  Future<Result<HandedIn>> handIn(UnsentAnswer step, {required String phoneKey});
}

/// While a student sits, the server is awake, and the outbox sends again.
const _timeout = Duration(seconds: 15);

/// Only our server says ok, once for each answer. Anything else, such as a
/// Wi-Fi login page, must not count as saved.
List<AppError?> _replies(Map<String, dynamic> json, int sent) {
  final results = json['results'] as List;
  if (results.length != sent) throw const FormatException('Not one result for each answer.');
  return [
    for (final result in results.cast<Map<String, dynamic>>())
      result['ok'] as bool ? null : readError(result['error'] as Map<String, dynamic>),
  ];
}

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
  Future<Result<List<AppError?>>> answers(List<UnsentAnswer> steps, {required String phoneKey}) =>
      _api.post(
        '/tests/${steps.first.sitting.paperId}/answers',
        {
          'phoneKey': phoneKey,
          'answers': [
            for (final step in steps)
              {
                'questionId': step.questionId,
                'answer': step.answer,
                'timeTakenMs': step.timeTakenMs,
                'secondsLeft': step.secondsLeft,
              },
          ],
        },
        (json) => _replies(json, steps.length),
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

  /// They count by when they arrive (SD-6), so the time left isn't sent.
  @override
  Future<Result<List<AppError?>>> answers(List<UnsentAnswer> steps, {required String phoneKey}) =>
      _api.post(
        '/competitions/${steps.first.sitting.paperId}/answers',
        {
          'phoneKey': phoneKey,
          'answers': [
            for (final step in steps)
              {
                'paperId': step.questionId,
                'answerGiven': step.answer,
                'timeTakenMs': step.timeTakenMs,
              },
          ],
        },
        (json) => _replies(json, steps.length),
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
