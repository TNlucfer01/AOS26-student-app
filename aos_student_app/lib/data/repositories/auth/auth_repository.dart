// AOS26: who is logged in, for the whole app, from the server and the phone's
// secure storage.
//
// The token has no end date: the student stays logged in until Log out. The
// server ends it when the student is archived or not approved yet, or the
// academy's login is paused, and then the app shows the login page with the server's words.

import '../../../domain/models/app_error.dart';
import '../../../domain/models/student.dart';
import '../../../utils/quiet_notifier.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_session.dart';
import '../../services/api/model/login_response.dart';
import '../../services/external_link_service.dart';
import '../../services/last_loaded_storage_service.dart';
import '../../services/token_storage_service.dart';

enum AuthStatus {
  /// Reading the saved token and asking the server.
  checking,

  /// No token, or it no longer works: show the login page.
  loggedOut,

  /// Logged in: show the tabs.
  loggedIn,

  /// A token is saved but the server can't be asked: show Try again.
  offline,
}

class AuthRepository extends QuietNotifier {
  AuthRepository({
    required ApiClient apiClient,
    required TokenStorageService tokenStorage,
    required this._lastLoaded,
    required this._links,
  }) : _api = apiClient,
       _tokens = tokenStorage,
       _session = apiClient.session {
    _session.addEndedListener(_handleSessionEnded);
  }

  final ApiClient _api;
  final TokenStorageService _tokens;
  final LastLoadedStorageService _lastLoaded;
  final ExternalLinkService _links;
  final ApiSession _session;

  AuthStatus _status = AuthStatus.checking;
  AuthStatus get status => _status;

  Student? _student;

  /// The student who is logged in, or null.
  Student? get student => _student;

  /// The tests bring newer facts, such as a new Level or a corrected name.
  /// The same answer says whether the login is limited.
  void updateStudent(Student newer, {required String? limited}) {
    _student = newer;
    _limited = limited;
    notifyListeners();
  }

  String? _limited;

  /// Why the login can open so little now (the academy's login is paused), in
  /// the server's words; null when it can open everything. Only a new answer of
  /// the server says so, never the copy saved on the phone.
  String? get limited => _limited;

  LoginEnded? _endedReason;

  /// Why the server ended the last login, or null after a normal Log out.
  LoginEnded? get endedReason => _endedReason;

  /// Reads the saved token and asks the server who it is. Call once when the
  /// app opens, and from Try again.
  Future<void> start() async {
    _set(AuthStatus.checking);
    String? saved;
    try {
      saved = await _tokens.read();
    } on Exception {
      // The phone can't read it: show the login page, not a spinner for ever.
    }
    if (saved == null) return _set(AuthStatus.loggedOut);
    _session.token = saved;
    // Seen on this phone before: open at once, with or without internet. Home
    // loads straight away, and a refusal there ends the login.
    if (await _lastLoaded.read(saved) case final last?) {
      _student = last.tests.student;
      return _set(AuthStatus.loggedIn);
    }
    switch (await _api.getMe()) {
      case Ok(:final value):
        _student = value;
        _set(AuthStatus.loggedIn);
      case Failure(:final error):
        if (error is LoginEnded) {
          await _forget(error);
        } else {
          // Keep the token: only the server may end the login.
          _set(AuthStatus.offline);
        }
    }
  }

  /// Fails with an AppError the login page shows.
  Future<Result<void>> login({required String rollNumber, required String password}) async =>
      _logIn(await _api.login(rollNumber: rollNumber, password: password));

  /// The same with the key of a pressed login link (SD-25).
  Future<Result<void>> loginWithLink(String key) async => _logIn(await _api.loginWithLink(key));

  Future<Result<void>> _logIn(Result<LoginResponse> answer) async {
    switch (answer) {
      case Ok(:final value):
        await _tokens.write(value.token);
        _session.token = value.token;
        _student = value.student;
        _endedReason = null;
        _set(AuthStatus.loggedIn);
        return const Result.ok(null);
      case Failure(:final error):
        return Result.failure(error);
    }
  }

  /// Opens a link outside the app, such as a WhatsApp chat with the academy.
  /// False when no app on the phone can open it.
  Future<bool> openLink(Uri url) => _links.open(url);

  /// Forgets the login on this phone. Other phones stay logged in. Throws, and
  /// stays logged in, if the phone can't forget the token: the next child
  /// must not find this login still open.
  Future<Result<void>> logout() async {
    await _tokens.clear();
    _session.token = null;
    await _lastLoaded.clear();
    _end();
    return const Result.ok(null);
  }

  /// The server refused the token while the app was in use. start() handles
  /// its own refusal.
  void _handleSessionEnded(LoginEnded reason) {
    if (_status == AuthStatus.loggedIn) _forget(reason);
  }

  Future<void> _forget(LoginEnded reason) async {
    _session.token = null;
    try {
      await _tokens.clear();
    } on Exception {
      // The server refuses this token anyway.
    }
    await _lastLoaded.clear();
    _end(reason);
  }

  void _end([LoginEnded? reason]) {
    _session.token = null;
    _student = null;
    _limited = null;
    _endedReason = reason;
    _set(AuthStatus.loggedOut);
  }

  void _set(AuthStatus next) {
    _status = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _session.removeEndedListener(_handleSessionEnded);
    super.dispose();
  }
}
