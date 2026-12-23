// AOS26: who is logged in, for the whole app, from the server and the phone's
// secure storage.
//
// The token has no end date: the student stays logged in until Log out. The
// server ends it when the academy archives the student, and then the app shows
// the login page with the server's words.

import 'package:flutter/foundation.dart';

import '../../../domain/models/student.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/api/api_exception.dart';
import '../../services/api/api_session.dart';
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

class AuthRepository extends ChangeNotifier {
  AuthRepository({required ApiClient apiClient, required TokenStorageService tokenStorage})
    : _api = apiClient,
      _tokens = tokenStorage,
      _session = apiClient.session {
    _session.addEndedListener(_forget);
  }

  final ApiClient _api;
  final TokenStorageService _tokens;
  final ApiSession _session;

  AuthStatus _status = AuthStatus.checking;
  AuthStatus get status => _status;

  Student? _student;

  /// The student who is logged in, or null.
  Student? get student => _student;

  ApiException? _endedReason;

  /// Why the server ended the last login, or null after a normal Log out.
  ApiException? get endedReason => _endedReason;

  /// Reads the saved token and asks the server who it is. Call once when the
  /// app opens, and from Try again.
  Future<void> start() async {
    _set(AuthStatus.checking);
    final saved = await _tokens.read();
    if (saved == null) return _set(AuthStatus.loggedOut);
    _session.token = saved;
    switch (await _api.getMe()) {
      case Ok(:final value):
        _student = value;
        _set(AuthStatus.loggedIn);
      case Failure(:final error):
        // A refused token was already forgotten through the session listener.
        // Anything else keeps the login: only the server may end it.
        if (error is! ApiException || !error.endsLogin) _set(AuthStatus.offline);
    }
  }

  /// Fails with an ApiException the login page shows.
  Future<Result<void>> login({required String rollNumber, required String password}) async {
    switch (await _api.login(rollNumber: rollNumber, password: password)) {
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

  /// Forgets the login on this phone. Other phones stay logged in.
  Future<void> logout() => _forget();

  Future<void> _forget([ApiException? reason]) async {
    _session.token = null;
    _student = null;
    _endedReason = reason;
    await _tokens.clear();
    _set(AuthStatus.loggedOut);
  }

  void _set(AuthStatus next) {
    _status = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _session.removeEndedListener(_forget);
    super.dispose();
  }
}
