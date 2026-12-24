// AOS26: what is asked again, and when. A new repository joins the list in
// config/dependencies.dart, and nothing else has to know it.

import 'dart:async';

import '../auth/auth_repository.dart';

enum Moment {
  /// Home opened, or was pulled down.
  homeLoads,

  /// The family came back to the app.
  cameBack,

  /// A Phone alert came while the app is open.
  alertArrived,
}

class Joined {
  const Joined(this.load, {this.on = Moment.values, this.loggedOutToo = false});

  final Future<void> Function() load;
  final List<Moment> on;

  /// Most need to know whose they are; without a login they wait.
  final bool loggedOutToo;
}

class Refresh {
  Refresh({required this._auth, required this._joined});

  final AuthRepository _auth;
  final List<Joined> _joined;

  void now(Moment moment) {
    final loggedIn = _auth.status == AuthStatus.loggedIn;
    for (final joined in _joined) {
      if (joined.on.contains(moment) && (loggedIn || joined.loggedOutToo)) {
        unawaited(joined.load());
      }
    }
  }
}
