// AOS26: the student's Competitions, for the Competitions tab and Home, and the
// exam they sit. All read this one copy. It asks again by itself when a Slot opens or closes, by
// the server's clock, so a wrong clock on the phone changes nothing.

import 'dart:async';

import '../../../domain/models/freshness.dart';
import '../../../domain/models/handed_in.dart';
import '../../../domain/models/running_test.dart';
import '../../../domain/models/student_competition.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../loaded_list.dart';
import '../sittings/sitting_repository.dart';

class CompetitionsRepository extends SittingRepository {
  CompetitionsRepository({
    required super.apiClient,
    required super.unsentAnswers,
    required super.phoneKey,
    required super.auth,
  }) : _api = apiClient;

  final ApiClient _api;

  late final LoadedList<List<StudentCompetition>> _list = LoadedList(
    session: _api.session,
    onNewLogin: (_) async {
      _change?.cancel();
      return null;
    },
    fetch: () async {
      await sendUnsent(); // first, so the list counts them
      return _api.getCompetitions();
    },
    onAnswer: _waitForChange,
    onChanged: notifyListeners,
  );

  /// The newest exam day first; null before the first load.
  List<StudentCompetition>? get competitions => _list.value;

  Freshness get freshness => _list.freshness;

  /// The server has been asked and hasn't answered yet.
  bool get refreshing => _list.refreshing;

  Future<Result<void>> load() => _list.load();

  @override
  Future<void> reload() => _list.reload();

  /// Rings when the next Slot opens or closes.
  Timer? _change;

  void _waitForChange(Result<List<StudentCompetition>> answer) {
    final changes = [
      for (final e in competitions ?? const <StudentCompetition>[]) ?e.secondsToChange,
    ]..sort();
    if (answer is Ok) _change?.cancel();
    if (changes.isEmpty) return;
    // After a failure a Slot may open meanwhile, so don't wait for the family
    // to pull down.
    _askAgainAfter(Duration(seconds: answer is Ok ? changes.first : 30));
  }

  void _askAgainAfter(Duration wait) {
    _change?.cancel();
    _change = Timer(wait, load);
  }

  @override
  SittingKind get kind => SittingKind.exam;

  @override
  Future<Result<RunningTest>> sendStart(
    int id, {
    required String phoneKey,
    required bool takeOver,
  }) => _api.startExam(id, phoneKey: phoneKey, takeOver: takeOver);

  @override
  Future<Result<void>> sendAnswer(UnsentAnswer step, String phoneKey) => _api.saveExamAnswer(
    phoneKey: phoneKey,
    competitionId: step.testId,
    questionId: step.questionId!,
    answer: step.answer,
    timeTakenMs: step.timeTakenMs,
  );

  @override
  Future<Result<HandedIn>> sendHandIn(
    int id, {
    required String phoneKey,
    required int secondsLeft,
  }) async => switch (await _api.handInExam(id, phoneKey: phoneKey)) {
    Ok(value: final timeUp) => Result.ok(HandedIn(timeUp: timeUp, marks: null)),
    Failure(:final error) => Result.failure(error),
  };

  @override
  void dispose() {
    _change?.cancel();
    _list.close();
    super.dispose();
  }
}
