// AOS26: the student's Competitions, for the tab (C-1, C-8) and for the page
// of one (C-2, C-7).

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/repositories/competitions/competitions_repository.dart';
import '../../../domain/models/found.dart';
import '../../../domain/models/student_competition.dart';
import '../../../domain/models/what_now.dart';
import '../../core/loaded_viewmodel.dart';
import '../../take_test/view_models/sitting_rules.dart';

class CompetitionsViewModel extends LoadedViewModel<List<StudentCompetition>> {
  CompetitionsViewModel({
    required CompetitionsRepository competitionsRepository,
    required this._auth,
  }) : _repository = competitionsRepository,
       super(competitionsRepository, competitionsRepository.list) {
    follow(_auth);
  }

  final CompetitionsRepository _repository;
  final AuthRepository _auth;

  /// Why the login can open so little now, or null.
  String? get limited => _auth.limited;

  /// Slots to come or open now, the soonest first.
  List<StudentCompetition> get comingUp => _where(_isComingUp).reversed.toList();

  /// The newest first.
  List<StudentCompetition> get finished => _where((e) => !_isComingUp(e));

  Found<StudentCompetition> find(int id) => _repository.find(id);

  WhatNow whatNow(StudentCompetition competition) => _repository.whatNow(competition);

  /// What becomes of an exam whose hand-in is on this phone.
  String waitingWords(StudentCompetition competition) {
    final sittings = _repository.sittings;
    final status = sittings.statusOf(sittings.idOf(competition.id));
    return SittingRules.exam.waiting(noInternet: status.noInternet);
  }

  static bool _isComingUp(StudentCompetition competition) =>
      competition.state == CompetitionState.coming || competition.state == CompetitionState.open;

  List<StudentCompetition> _where(bool Function(StudentCompetition competition) test) =>
      (value ?? const []).where(test).toList();
}
