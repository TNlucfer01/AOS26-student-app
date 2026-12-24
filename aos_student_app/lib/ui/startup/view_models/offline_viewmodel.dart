// AOS26: a login is saved but the server can't be reached: Try again.

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/view_model.dart';

class OfflineViewModel extends ViewModel {
  OfflineViewModel({required AuthRepository authRepository}) : _auth = authRepository {
    retry = command(
      Command0<void>(() async {
        await _auth.start();
        return const Result.ok(null);
      }),
    );
  }

  final AuthRepository _auth;

  late final Command0<void> retry;
}
