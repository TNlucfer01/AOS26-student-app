// AOS26: Profile (U-1, U-2): who is logged in, Call and WhatsApp for the
// academy, and Log out, which asks first.

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/repositories/tests/tests_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../data/services/external_link_service.dart';
import '../../../domain/models/student.dart';
import '../../../utils/command.dart';
import '../../../utils/phone.dart';
import '../../../utils/result.dart';
import '../../core/command_api_error.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required AuthRepository authRepository,
    required TestsRepository testsRepository,
    required this._links,
  }) : student = testsRepository.tests?.student ?? authRepository.student! {
    call = Command0<void>(() => _open(callLink(student.academyPhone), student.academyPhone));
    whatsapp = Command0<void>(
      () => _open(whatsappLink(student.academyWhatsapp), student.academyWhatsapp),
    );
    logout = Command0<void>(authRepository.logout);
  }

  final ExternalLinkService _links;

  /// The newest the server sent: the Level can change after the login.
  final Student student;

  late final Command0<void> call;
  late final Command0<void> whatsapp;
  late final Command0<void> logout;

  /// Why Call or WhatsApp didn't open, or null.
  String? get linkError => call.errorMessage ?? whatsapp.errorMessage;

  /// "Log out?" shows (U-2).
  bool get askingToLogOut => _askingToLogOut;
  bool _askingToLogOut = false;

  void askToLogOut(bool ask) {
    _askingToLogOut = ask;
    notifyListeners();
  }

  Future<Result<void>> _open(Uri link, String number) async {
    call.clearResult();
    whatsapp.clearResult();
    if (await _links.open(link)) return const Result.ok(null);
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
    call.dispose();
    whatsapp.dispose();
    logout.dispose();
    super.dispose();
  }
}
