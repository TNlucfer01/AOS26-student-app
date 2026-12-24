// AOS26: Home (H-1, H-3 to H-7): the exam that is open, the test to take, the last result, the Level
// and whether a new version of the app is ready.

import 'dart:async';

import '../../../data/repositories/app_update/app_update_repository.dart';
import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/repositories/competitions/competitions_repository.dart';
import '../../../data/repositories/messages/messages_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/student_competition.dart';
import '../../../domain/models/student.dart';
import '../../../domain/models/what_now.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../tests/view_models/tests_viewmodel.dart';

class HomeViewModel extends TestsViewModel {
  HomeViewModel({
    required AuthRepository authRepository,
    required super.testsRepository,
    required MessagesRepository messagesRepository,
    required CompetitionsRepository competitionsRepository,
    required AppUpdateRepository appUpdateRepository,
  }) : _auth = authRepository,
       _atLogin = authRepository.student!,
       _messages = messagesRepository,
       _competitions = competitionsRepository,
       _update = appUpdateRepository {
    download = Command0<void>(_download);
    _update.addListener(notifyListeners);
    _competitions.addListener(notifyListeners);
  }

  final MessagesRepository _messages;
  final CompetitionsRepository _competitions;
  final AppUpdateRepository _update;
  final AuthRepository _auth;

  /// Shows while Log out closes the page.
  final Student _atLogin;

  Student get student => _auth.student ?? _atLogin;

  @override
  Future<Result<void>> loadPage() {
    unawaited(_update.check());
    unawaited(_messages.load()); // for the bell
    unawaited(_competitions.load());
    return super.loadPage();
  }

  /// The exams to sit now.
  List<StudentCompetition> get openExams =>
      _competitions.competitions
          ?.where((c) => whatNowForExam(c, handInWaits: _competitions.handInWaits(c.id)).canOpen)
          .toList() ??
      const [];

  /// Not while a test runs or an exam is open: the time goes on during a
  /// download.
  bool get newVersionReady =>
      _update.downloadPage != null &&
      openExams.isEmpty &&
      !(tests?.toTake.any((t) => t.running) ?? false);

  /// Opens the page to download the new version from.
  late final Command0<void> download;

  Future<Result<void>> _download() async {
    final page = _update.downloadPage!;
    if (await _update.open(page)) return const Result.ok(null);
    return Result.failure(ApiException.cantOpenLink(instead: 'In your browser, go to $page'));
  }

  @override
  void dispose() {
    _update.removeListener(notifyListeners);
    _competitions.removeListener(notifyListeners);
    download.dispose();
    super.dispose();
  }
}
