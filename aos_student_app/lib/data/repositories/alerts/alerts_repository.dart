// AOS26: whose alerts reach this phone, and which one was pressed. Alerts are
// a bonus: when anything here fails, every message still waits in the app.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/phone_alert_service.dart';
import '../auth/auth_repository.dart';

class AlertsRepository extends ChangeNotifier {
  AlertsRepository({required ApiClient apiClient, required this._alerts, required this._auth})
    : _api = apiClient {
    _auth.addListener(_onAuthChanged);
    _pressedAlerts = _alerts.pressed.listen(_onPressed, onError: _report);
  }

  final ApiClient _api;
  final PhoneAlertService _alerts;
  final AuthRepository _auth;
  late final StreamSubscription<int> _pressedAlerts;

  /// An alert came while the app is open.
  Stream<void> get arrived => _alerts.arrived.handleError(_report);

  int? _pressed;

  /// The message whose alert was pressed, once.
  int? takePressed() {
    final id = _pressed;
    _pressed = null;
    return id;
  }

  void _onPressed(int messageId) {
    // It was for whoever logged out, not for the next child to log in.
    if (_auth.status == AuthStatus.loggedOut) return;
    _pressed = messageId;
    notifyListeners();
  }

  AuthStatus? _lastStatus;

  void _onAuthChanged() {
    // Only newer facts about the student: the login is the same.
    if (_auth.status == _lastStatus) return;
    _lastStatus = _auth.status;
    if (_auth.status == AuthStatus.loggedOut) _pressed = null;
    // Not part of sync: the question can stay on the screen for long.
    if (_auth.status == AuthStatus.loggedIn) {
      unawaited(_alerts.askPermission().catchError(_report));
    }
    sync();
  }

  /// One at a time, so a slow Log out can't end the next child's token.
  Future<void> _syncing = Future.value();

  /// Gives this phone's alerts to whoever is logged in now, or stops them. Again
  /// when the family comes back to the app: it may have had no internet.
  Future<void> sync() => _syncing = _syncing.then((_) => _sync()).catchError(_report);

  /// The login and token the server knows.
  (String, String)? _registered;

  Future<void> _sync() async {
    if (_auth.status == AuthStatus.loggedOut) {
      _registered = null;
      await _alerts.clearShown(); // the next child must not see them
      return _alerts.endToken();
    }
    final login = _api.session.token;
    if (_auth.status != AuthStatus.loggedIn || login == null) return;
    final token = await _alerts.token();
    // They may have logged out meanwhile; the next sync is waiting then.
    if (token == null || _api.session.token != login || _registered == (login, token)) return;
    if (await _api.registerPhone(token) is Ok<void>) _registered = (login, token);
  }

  void _report(Object error) => debugPrint('Phone alerts: $error');

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _pressedAlerts.cancel();
    super.dispose();
  }
}
