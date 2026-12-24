// AOS26: the student's Competitions, for the tab (C-1, C-8) and for the page
// of one (C-2, C-7).

import 'package:flutter/foundation.dart';

import '../../../data/repositories/competitions/competitions_repository.dart';
import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/freshness.dart';
import '../../../domain/models/student_competition.dart';
import '../../../domain/models/what_now.dart';
import '../../../utils/command.dart';

class CompetitionsViewModel extends ChangeNotifier {
  CompetitionsViewModel({
    required CompetitionsRepository competitionsRepository,
    required TestsRepository testsRepository,
  }) : _repository = competitionsRepository,
       _tests = testsRepository {
    load = Command0<void>(_repository.load)..execute();
    _repository.addListener(notifyListeners);
    _repository.sittings.addListener(notifyListeners);
    _tests.addListener(notifyListeners);
  }

  final CompetitionsRepository _repository;
  final TestsRepository _tests;

  /// Why the login can open so little now, or null. It comes with the tests.
  String? get limited => _tests.tests?.limited;

  late final Command0<void> load;

  bool get loaded => _repository.competitions != null;

  /// Slots to come or open now, the soonest first.
  List<StudentCompetition> get comingUp => _where(_isComingUp).reversed.toList();

  /// The newest first.
  List<StudentCompetition> get finished => _where((e) => !_isComingUp(e));

  StudentCompetition? find(int id) => _repository.find(id);

  WhatNow whatNow(StudentCompetition competition) => _repository.whatNow(competition);

  Freshness get freshness => _repository.freshness;

  /// The server has been asked and hasn't answered yet.
  bool get refreshing => _repository.refreshing;

  static bool _isComingUp(StudentCompetition competition) =>
      competition.state == CompetitionState.coming || competition.state == CompetitionState.open;

  List<StudentCompetition> _where(bool Function(StudentCompetition competition) test) =>
      (_repository.competitions ?? const []).where(test).toList();

  @override
  void dispose() {
    _repository.removeListener(notifyListeners);
    _repository.sittings.removeListener(notifyListeners);
    _tests.removeListener(notifyListeners);
    load.dispose();
    super.dispose();
  }
}
