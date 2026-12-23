// AOS26: Home (H-1, H-4 to H-7): the test to take, the last result and the
// Level. Log out moves to Profile with ticket #14.

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/models/student.dart';
import '../../../utils/command.dart';
import '../../tests/view_models/tests_viewmodel.dart';

class HomeViewModel extends TestsViewModel {
  HomeViewModel({required AuthRepository authRepository, required super.testsRepository})
    : _atLogin = authRepository.student! {
    logout = Command0<void>(authRepository.logout);
  }

  final Student _atLogin;

  Student get student => tests?.student ?? _atLogin;

  /// The name in "Hi, Anu". A first name that is only an initial keeps the rest.
  String get shortName {
    final first = student.name.split(' ').first;
    return first.replaceAll('.', '').length > 1 ? first : student.name;
  }

  late final Command0<void> logout;

  @override
  void dispose() {
    logout.dispose();
    super.dispose();
  }
}
