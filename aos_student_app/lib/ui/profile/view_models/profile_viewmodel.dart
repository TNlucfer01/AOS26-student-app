// AOS26: Profile (U-1, U-2): who is logged in, Call and WhatsApp for the
// academy, and Log out, which asks first.

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/repositories/tests/tests_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/student.dart';
import '../../../utils/command.dart';
import '../../../utils/phone.dart';
import '../../../utils/result.dart';
import '../../core/command_api_error.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required AuthRepository authRepository,
    required TestsRepository testsRepository,
  }) : _auth = authRepository,
       _tests = testsRepository,
       _atLogin = authRepository.student! {
    _tests.addListener(notifyListeners);
    call = Command0<void>(() => _open(callLink(student.academyPhone), student.academyPhone));
    whatsapp = Command0<void>(
      () => _open(whatsappLink(student.academyWhatsapp), student.academyWhatsapp),
    );
    logout = Command0<void>(authRepository.logout);
  }

  final AuthRepository _auth;
  final TestsRepository _tests;
  final Student _atLogin;

  /// The newest the server sent: the academy may have just corrected it.
  Student get student => _tests.tests?.student ?? _atLogin;

  late final Command0<void> call;
  late final Command0<void> whatsapp;
  late final Command0<void> logout;

  /// Why Call or WhatsApp didn't open, or null.
  String? get linkError => call.errorMessage ?? whatsapp.errorMessage;

  /// "Log out?" shows (U-2).
  bool get askingToLogOut => _askingToLogOut;
  bool _askingToLogOut = false;

  void askToLogOut(bool ask) {
    logout.clearResult();
    _askingToLogOut = ask;
    notifyListeners();
  }

  Future<Result<void>> _open(Uri link, String number) async {
    call.clearResult();
    whatsapp.clearResult();
    if (await _auth.openLink(link)) return const Result.ok(null);
    return Result.failure(
      ApiException(
        status: 0,
        code: 'CANT_OPEN',
        message: "That didn't open. The academy's number is ${formatPhone(number)}.",
      ),
    );
  }

  @override
  void dispose() {
    _tests.removeListener(notifyListeners);
    call.dispose();
    whatsapp.dispose();
    logout.dispose();
    super.dispose();
  }
}
