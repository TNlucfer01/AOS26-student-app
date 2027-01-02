// AOS26: a pressed login link (SD-25) that waits until the app knows whether
// somebody is logged in. The login page uses it; for a student who is logged in
// already it is dropped, so it can't log in the next child after Log out.

import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;

import '../../../utils/quiet_notifier.dart';
import '../../services/login_link_service.dart';
import '../auth/auth_repository.dart';

class LoginLinkRepository extends QuietNotifier {
  LoginLinkRepository({required this._links, required this._auth}) {
    _auth.addListener(_dropWhenLoggedIn);
    _pressed = _links.pressed.listen(_onPressed, onError: _report);
  }

  final LoginLinkService _links;
  final AuthRepository _auth;
  late final StreamSubscription<String> _pressed;

  String? _key;

  /// The key of the pressed link, once.
  String? takeKey() {
    final key = _key;
    _key = null;
    return key;
  }

  void _onPressed(String key) {
    _key = key;
    _dropWhenLoggedIn();
    notifyListeners();
  }

  void _dropWhenLoggedIn() {
    if (_auth.status == AuthStatus.loggedIn) _key = null;
  }

  void _report(Object error) => debugPrint('Login link: $error');

  @override
  void dispose() {
    _auth.removeListener(_dropWhenLoggedIn);
    _pressed.cancel();
    super.dispose();
  }
}
