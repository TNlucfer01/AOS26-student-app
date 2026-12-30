// AOS26: the student's Competitions, for the Competitions tab and Home. All
// read this one copy. It loads again by itself when a Slot opens or closes, by
// the server's clock, so a wrong clock on the phone changes nothing.

import '../../../domain/models/found.dart';
import '../../../domain/models/student_competition.dart';
import '../../../domain/models/what_now.dart';
import '../../../utils/dates.dart';
import '../../../utils/quiet_notifier.dart';
import '../../services/api/api_client.dart';
import '../loaded_list.dart';
import '../sittings/sitting_repository.dart';

class CompetitionsRepository extends QuietNotifier {
  CompetitionsRepository({required ApiClient apiClient, required this.sittings})
    : _api = apiClient {
    sittings
      ..onListChanged = list.reload
      ..addListener(notifyListeners);
  }

  final ApiClient _api;

  /// Sitting an exam. It ends with this list.
  final SittingRepository sittings;

  late final LoadedList<List<StudentCompetition>> list = LoadedList(
    session: _api.session,
    fetch: () async {
      await sittings.sendUnsent(); // first, so the list counts them
      return _api.getCompetitions();
    },
    secondsToChange: (competitions) {
      final changes = [for (final c in competitions) ?c.secondsToChange]..sort();
      return changes.firstOrNull;
    },
    onChanged: notifyListeners,
  );

  /// The newest exam day first; null before the first load.
  List<StudentCompetition>? get competitions => list.value;

  Found<StudentCompetition> find(int id) =>
      list.find((all) => all.where((c) => c.id == id).firstOrNull);

  WhatNow whatNow(StudentCompetition exam) =>
      whatNowForExam(exam, sitting: sittings.statusOf(sittings.idOf(exam.id)));

  /// The exams to sit now.
  List<StudentCompetition> get openExams => [
    for (final exam in competitions ?? const <StudentCompetition>[])
      if (whatNow(exam).canOpen) exam,
  ];

  /// The first exam still to come, or null.
  StudentCompetition? get nextExam {
    StudentCompetition? next;
    for (final exam in competitions ?? const <StudentCompetition>[]) {
      if (whatNow(exam) != WhatNow.notYet || exam.closesAt.isBefore(phoneNow())) continue;
      if (next == null || exam.opensAt.isBefore(next.opensAt)) next = exam;
    }
    return next;
  }

  @override
  void dispose() {
    list.close();
    sittings.dispose();
    super.dispose();
  }
}
