// AOS26: Home (H-1, H-4 to H-7): the test to take, the last result, the Level
// and whether a new version of the app is ready.

import '../../../data/repositories/app_update/app_update_repository.dart';
import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/student.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../tests/view_models/tests_viewmodel.dart';

class HomeViewModel extends TestsViewModel {
  HomeViewModel({
    required AuthRepository authRepository,
    required super.testsRepository,
    required AppUpdateRepository appUpdateRepository,
  }) : _atLogin = authRepository.student!,
       _update = appUpdateRepository {
    download = Command0<void>(_download);
    _update
      ..addListener(notifyListeners)
      ..check();
  }

  final AppUpdateRepository _update;
  final Student _atLogin;

  Student get student => tests?.student ?? _atLogin;

  bool get newVersionReady => _update.downloadPage != null;

  /// Opens the page to download the new version from.
  late final Command0<void> download;

  Future<Result<void>> _download() async {
    if (await _update.openDownloadPage()) return const Result.ok(null);
    return Result.failure(
      ApiException(
        status: 0,
        code: 'CANT_OPEN',
        message: "That didn't open. In your browser, go to ${_update.downloadPage}",
      ),
    );
  }

  @override
  void dispose() {
    _update.removeListener(notifyListeners);
    download.dispose();
    super.dispose();
  }
}
