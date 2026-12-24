// AOS26: the student's Competitions, for the Competitions tab and Home. All read this one copy. It asks again by itself when a Slot opens or closes, by
// the server's clock, so a wrong clock on the phone changes nothing.

import 'dart:async';

import '../../../domain/models/freshness.dart';
import '../../../domain/models/student_competition.dart';
import '../../../domain/models/what_now.dart';
import '../../../utils/quiet_notifier.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../loaded_list.dart';
import '../sittings/sitting_repository.dart';

class CompetitionsRepository extends QuietNotifier {
  CompetitionsRepository({required ApiClient apiClient, required this.sittings})
    : _api = apiClient {
    sittings.onListChanged = reload;
  }

  final ApiClient _api;

  /// Sitting an exam. It ends with this list.
  final SittingRepository sittings;

  late final LoadedList<List<StudentCompetition>> _list = LoadedList(
    session: _api.session,
    onNewLogin: (_) async {
      _change?.cancel();
      return null;
    },
    fetch: () async {
      await sittings.sendUnsent(); // first, so the list counts them
      return _api.getCompetitions();
    },
    onAnswer: _waitForChange,
    onChanged: notifyListeners,
  );

  /// The newest exam day first; null before the first load.
  List<StudentCompetition>? get competitions => _list.value;

  StudentCompetition? find(int id) => competitions?.where((c) => c.id == id).firstOrNull;

  WhatNow whatNow(StudentCompetition exam) =>
      whatNowForExam(exam, sitting: sittings.statusOf(exam.id));

  /// The exams to sit now.
  List<StudentCompetition> get openExams => [
    for (final exam in competitions ?? const <StudentCompetition>[])
      if (whatNow(exam).canOpen) exam,
  ];

  Freshness get freshness => _list.freshness;

  /// The server has been asked and hasn't answered yet.
  bool get refreshing => _list.refreshing;

  Future<Result<void>> load() => _list.load();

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
  void dispose() {
    _change?.cancel();
    _list.close();
    sittings.dispose();
    super.dispose();
  }
}
