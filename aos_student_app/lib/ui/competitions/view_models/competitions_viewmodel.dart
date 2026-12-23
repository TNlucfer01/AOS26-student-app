// AOS26: the student's Competitions, for the tab (C-1, C-8) and for the page
// of one (C-2, C-7).

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/competitions/competitions_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/student_competition.dart';
import '../../../utils/command.dart';

class CompetitionsViewModel extends ChangeNotifier {
  CompetitionsViewModel({required CompetitionsRepository competitionsRepository})
    : _repository = competitionsRepository {
    load = Command0<void>(_repository.load)..execute();
    _repository.addListener(notifyListeners);
  }

  final CompetitionsRepository _repository;

  late final Command0<void> load;

  /// The second tap of a double tap on the page before would start the exam.
  bool get justOpened => _opened.isActive;
  final Timer _opened = Timer(const Duration(milliseconds: 400), () {});

  bool get loaded => _repository.competitions != null;

  /// Slots to come or open now, the soonest first.
  List<StudentCompetition> get comingUp => _where(_isComingUp).reversed.toList();

  /// The newest first.
  List<StudentCompetition> get finished => _where((e) => !_isComingUp(e));

  StudentCompetition? find(int id) => _where((e) => e.id == id).firstOrNull;

  /// Handed in without internet, and still on this phone.
  bool handInWaits(int id) => _repository.handInWaits(id);

  /// The last load failed, so the exam times may have changed.
  bool get failed => _repository.problem != null;

  /// It failed because the server can't be reached.
  bool get offline => switch (_repository.problem) {
    ApiException(code: ApiErrorCodes.offline) => true,
    _ => false,
  };

  static bool _isComingUp(StudentCompetition competition) =>
      competition.state == CompetitionState.coming || competition.state == CompetitionState.open;

  List<StudentCompetition> _where(bool Function(StudentCompetition competition) test) =>
      (_repository.competitions ?? const []).where(test).toList();

  @override
  void dispose() {
    _repository.removeListener(notifyListeners);
    load.dispose();
    _opened.cancel();
    super.dispose();
  }
}
