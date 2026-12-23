// AOS26: Home (H-1, H-4 to H-7): the test to take, the last result and the
// Level.

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/models/student.dart';
import '../../tests/view_models/tests_viewmodel.dart';

class HomeViewModel extends TestsViewModel {
  HomeViewModel({required AuthRepository authRepository, required super.testsRepository})
    : _atLogin = authRepository.student!;

  final Student _atLogin;

  Student get student => tests?.student ?? _atLogin;
}
