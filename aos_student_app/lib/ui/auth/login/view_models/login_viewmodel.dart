// AOS26: Log in (L-1 to L-4). The server decides every answer; the view
// model only checks for empty fields first and keeps the last answer.

import 'dart:async';

import '../../../../data/repositories/auth/auth_repository.dart';
import '../../../../data/repositories/login_link/login_link_repository.dart';
import '../../../../domain/models/app_error.dart';
import '../../../../utils/command.dart';
import '../../../../utils/result.dart';
import '../../../core/command_error.dart';
import '../../../core/view_model.dart';

typedef Credentials = ({String rollNumber, String password});

class LoginViewModel extends ViewModel {
  LoginViewModel({
    required AuthRepository authRepository,
    required LoginLinkRepository loginLinkRepository,
  }) : _auth = authRepository,
       _link = loginLinkRepository,
       _endedMessage = authRepository.endedReason?.message {
    login = command(Command1<void, Credentials>(_login));
    _loginWithLink = command(Command1<void, String>(_auth.loginWithLink));
    follow(_link, _useLink);
    _useLink();
  }

  final AuthRepository _auth;
  final LoginLinkRepository _link;

  late final Command1<void, Credentials> login;
  late final Command1<void, String> _loginWithLink;

  /// The server is being asked, for the boxes or for a pressed link.
  bool get busy => login.running || _loginWithLink.running;

  /// Logs in by itself when the link of the login message was pressed (SD-25).
  void _useLink() {
    if (busy) return;
    final key = _link.takeKey();
    if (key == null) return;
    _endedMessage = null;
    login.clearResult();
    _loginWithLink.execute(key);
  }

  /// Why the server ended the last login; gone once the family tries again.
  String? _endedMessage;

  /// The words under each box that was left empty.
  Map<String, String> _empty = const {};

  String? fieldError(String field) =>
      login.error is WrongField ? _empty[field] ?? login.fieldError(field) : null;

  /// The words in the red box, or null.
  String? get problem {
    if (login.error is WrongField) return null;
    return login.errorMessage ?? _loginWithLink.errorMessage ?? _endedMessage;
  }

  /// Both boxes get a red edge (L-2).
  bool get wrongLogin => login.error is WrongLogin;

  /// 5 wrong passwords in a row: Log in is greyed out until the wait is over
  /// or the family types something else (a brother or sister can log in).
  bool get locked => login.error is LoginLocked;
  Timer? _unlock;

  /// Shows Log in again: the wait is over, or something was typed. The server
  /// still decides if the login is locked.
  void clearLock() {
    if (locked) login.clearResult();
  }

  Future<Result<void>> _login(Credentials c) async {
    _endedMessage = null;
    _loginWithLink.clearResult();
    final rollNumber = c.rollNumber.trim();
    _empty = {
      if (rollNumber.isEmpty) 'rollNumber': 'Enter your roll number.',
      if (c.password.isEmpty) 'password': 'Enter your password.',
    };
    if (_empty.entries.firstOrNull case final first?) {
      return Result.failure(WrongField(first.key, first.value));
    }
    final result = await _auth.login(rollNumber: rollNumber, password: c.password);
    if (result case Failure(error: LoginLocked(:final wait?))) {
      _unlock?.cancel();
      _unlock = Timer(wait, clearLock);
    }
    return result;
  }

  @override
  void dispose() {
    _unlock?.cancel();
    super.dispose();
  }
}
