// AOS26: the student's Competitions, for the Competitions tab and Home, and the
// exam they sit. All read this one copy. It asks again by itself when a Slot opens or closes, by
// the server's clock, so a wrong clock on the phone changes nothing.

import 'dart:async';

import '../../../domain/models/handed_in.dart';
import '../../../domain/models/running_test.dart';
import '../../../domain/models/student_competition.dart';
import '../../../domain/models/unsent_answer.dart';
import '../../../utils/one_load.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_session.dart';
import '../auth/auth_repository.dart';
import '../sittings/sitting_repository.dart';

class CompetitionsRepository extends SittingRepository {
  CompetitionsRepository({
    required super.apiClient,
    required super.unsentAnswers,
    required super.phoneKey,
    required this._auth,
  }) : _api = apiClient,
       _session = apiClient.session;

  final AuthRepository _auth;

  final ApiClient _api;
  final ApiSession _session;

  List<StudentCompetition>? _competitions;
  Exception? _problem;

  /// The login the above belong to. After Log out they are another child's, so
  /// nobody gets them.
  String? _owner;
  bool get _mine => _owner != null && _owner == _session.token;

  /// The newest exam day first; null before the first load.
  List<StudentCompetition>? get competitions => _mine ? _competitions : null;

  /// Why the last load failed, or null if it worked.
  Exception? get problem => _mine ? _problem : null;

  final _loading = OneLoad();

  Future<Result<void>> load() {
    final token = _session.token;
    if (token == null) return Future.value(const Result.ok(null));
    return _loading.run(token, _load);
  }

  /// Rings when the next Slot opens or closes.
  Timer? _change;

  /// A load already on its way may have left before the change.
  @override
  Future<void> reload() async {
    await _loading.running;
    await load();
  }

  Future<Result<void>> _load(String token) async {
    await null; // the page that asks may still be being built
    if (_owner != token) {
      _owner = token;
      _competitions = null;
      _problem = null;
      _change?.cancel();
    }
    await sendUnsent(); // first, so the list counts them
    final result = await _api.getCompetitions();
    // The child logged out while we waited: drop the answer.
    if (disposed || _session.token != token) return const Result.ok(null);
    switch (result) {
      case Ok(:final value):
        _competitions = value;
        _problem = null;
        final changes = [for (final e in value) ?e.secondsToChange]..sort();
        _change?.cancel();
        if (changes.isNotEmpty) _askAgainAfter(Duration(seconds: changes.first));
      case Failure(:final error):
        _problem = error;
        // A Slot may open meanwhile, so don't wait for the family to pull down.
        if (_competitions?.any((c) => c.secondsToChange != null) ?? false) {
          _askAgainAfter(const Duration(seconds: 30));
        }
    }
    notifyListeners();
    return result;
  }

  void _askAgainAfter(Duration wait) {
    _change?.cancel();
    _change = Timer(wait, load);
  }

  @override
  SittingKind get kind => SittingKind.exam;

  @override
  int? get studentId => _auth.student?.id;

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
    super.dispose();
  }
}
