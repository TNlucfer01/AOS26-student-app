// AOS26: Log in (L-1 to L-4). The server decides every answer; the view
// model only checks for empty fields first and keeps the last answer.

import 'dart:async';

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

  /// 5 wrong passwords in a row: Log in is greyed out until the wait is over
  /// or the family types something else (a brother or sister can log in).
  bool get locked => login.apiError?.code == ApiErrorCodes.locked;
  Timer? _unlock;

  /// Shows Log in again: the wait is over, or something was typed. The server
  /// still decides if the login is locked.
  void clearLock() {
    if (locked) login.clearResult();
  }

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
    final result = await _auth.login(rollNumber: rollNumber, password: c.password);
    if (result case Failure(error: ApiException(:final retryAfter?))) {
      _unlock?.cancel();
      _unlock = Timer(retryAfter, clearLock);
    }
    return result;
  }

  @override
  void dispose() {
    _unlock?.cancel();
    login.dispose();
    super.dispose();
  }
}
