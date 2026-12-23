// AOS26: Log in (L-1, L-2, L-4). The server decides every answer; the view
// model only checks for empty fields first and keeps the last answer.

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../data/services/api/api_exception.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';
import '../../../core/command_api_error.dart';

typedef Credentials = ({String rollNumber, String password});

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required AuthRepository authRepository})
    : _auth = authRepository,
      _endedMessage = authRepository.endedReason?.message {
    login = Command1<void, Credentials>(_login);
  }

  final AuthRepository _auth;

  late final Command1<void, Credentials> login;

  /// Why the server ended the last login; gone once the family tries again.
  String? _endedMessage;

  String? fieldError(String field) => login.fieldError(field);

  /// The words in the red box, or null.
  String? get problem => login.apiError?.field == null ? login.errorMessage ?? _endedMessage : null;

  /// Both boxes get a red edge (L-2).
  bool get wrongLogin => login.apiError?.code == ApiErrorCodes.wrongLogin;

  Future<Result<void>> _login(Credentials c) async {
    _endedMessage = null;
    final rollNumber = c.rollNumber.trim();
    if (rollNumber.isEmpty) {
      return const Result.failure(
        ApiException.invalid(field: 'rollNumber', message: 'Enter your roll number.'),
      );
    }
    if (c.password.isEmpty) {
      return const Result.failure(
        ApiException.invalid(field: 'password', message: 'Enter your password.'),
      );
    }
    return _auth.login(rollNumber: rollNumber, password: c.password);
  }

  @override
  void dispose() {
    login.dispose();
    super.dispose();
  }
}
