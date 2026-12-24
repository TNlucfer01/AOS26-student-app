// AOS26: Profile (U-1, U-2): who is logged in, Call and WhatsApp for the
// academy, and Log out, which asks first.

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/models/app_error.dart';
import '../../../domain/models/student.dart';
import '../../../utils/command.dart';
import '../../../utils/phone.dart';
import '../../../utils/result.dart';
import '../../core/command_error.dart';
import '../../core/view_model.dart';

class ProfileViewModel extends ViewModel {
  ProfileViewModel({required AuthRepository authRepository})
    : _auth = authRepository,
      _atLogin = authRepository.student! {
    follow(_auth);
    call = command(
      Command0<void>(() => _open(callLink(student.academyPhone), student.academyPhone)),
    );
    whatsapp = command(
      Command0<void>(() => _open(whatsappLink(student.academyWhatsapp), student.academyWhatsapp)),
    );
    logout = command(Command0<void>(authRepository.logout));
  }

  final AuthRepository _auth;

  /// Shows while Log out closes the page.
  final Student _atLogin;

  /// The newest the server sent: the academy may have just corrected it.
  Student get student => _auth.student ?? _atLogin;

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
    return Result.failure(CantOpenLink(instead: "The academy's number is ${formatPhone(number)}."));
  }
}
