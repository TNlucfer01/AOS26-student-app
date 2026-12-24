// AOS26: the server's calls for sitting something. A test and an exam have
// their own addresses and answers; SittingRepository treats both the same.

import '../../../domain/models/handed_in.dart';
import '../../../domain/models/running_test.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';

abstract interface class SittingServer {
  SittingKind get kind;

  Future<Result<RunningTest>> start(int id, {required String phoneKey, required bool takeOver});

  Future<Result<void>> answer(UnsentAnswer step, {required String phoneKey});

  Future<Result<HandedIn>> handIn(int id, {required String phoneKey, required int secondsLeft});
}

class TestsOnServer implements SittingServer {
  TestsOnServer(this._api);

  final ApiClient _api;

  @override
  SittingKind get kind => SittingKind.test;

  @override
  Future<Result<RunningTest>> start(int id, {required String phoneKey, required bool takeOver}) =>
      _api.startTest(id, phoneKey: phoneKey, takeOver: takeOver);

  @override
  Future<Result<void>> answer(UnsentAnswer step, {required String phoneKey}) => _api.saveAnswer(
    phoneKey: phoneKey,
    testId: step.testId,
    questionId: step.questionId!,
    answer: step.answer,
    timeTakenMs: step.timeTakenMs,
    secondsLeft: step.secondsLeft,
  );

  @override
  Future<Result<HandedIn>> handIn(
    int id, {
    required String phoneKey,
    required int secondsLeft,
  }) async => switch (await _api.handIn(id, phoneKey: phoneKey, secondsLeft: secondsLeft)) {
    Ok(:final value) => Result.ok(HandedIn(timeUp: value.timeUp, marks: value)),
    Failure(:final error) => Result.failure(error),
  };
}

class ExamsOnServer implements SittingServer {
  ExamsOnServer(this._api);

  final ApiClient _api;

  @override
  SittingKind get kind => SittingKind.exam;

  @override
  Future<Result<RunningTest>> start(int id, {required String phoneKey, required bool takeOver}) =>
      _api.startExam(id, phoneKey: phoneKey, takeOver: takeOver);

  @override
  Future<Result<void>> answer(UnsentAnswer step, {required String phoneKey}) => _api.saveExamAnswer(
    phoneKey: phoneKey,
    competitionId: step.testId,
    questionId: step.questionId!,
    answer: step.answer,
    timeTakenMs: step.timeTakenMs,
  );

  @override
  Future<Result<HandedIn>> handIn(
    int id, {
    required String phoneKey,
    required int secondsLeft,
  }) async => switch (await _api.handInExam(id, phoneKey: phoneKey)) {
    Ok(value: final timeUp) => Result.ok(HandedIn(timeUp: timeUp, marks: null)),
    Failure(:final error) => Result.failure(error),
  };
}
