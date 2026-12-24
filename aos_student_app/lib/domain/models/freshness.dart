// AOS26: how new the list on a page is. A loaded list is exactly one of these,
// and every page draws that.

import 'app_error.dart';

sealed class Freshness {
  const Freshness();
}

/// Nothing to show yet; the server was asked.
class Loading extends Freshness {
  const Loading();
}

class Fresh extends Freshness {
  const Fresh();
}

/// It is from a while ago, and the server hasn't answered yet.
class MayBeOld extends Freshness {
  const MayBeOld();
}

/// The last load failed: the server can't be reached.
class Offline extends Freshness {
  const Offline();
}

/// Shut while the academy's login is paused.
class Shut extends Freshness {
  const Shut(this.reason);

  /// The server's words.
  final String reason;
}

/// The last load failed for another reason.
class LoadFailed extends Freshness {
  const LoadFailed();
}

/// What a page says when loading failed with [error].
Freshness whyNotLoaded(AppError error) => switch (error) {
  NoInternet() => const Offline(),
  ShutForNow(:final message) => Shut(message),
  ServerTrouble() ||
  LoginEnded() ||
  WrongLogin() ||
  LoginLocked() ||
  WrongField() ||
  TestMoved() ||
  TestOver() ||
  CantOpenLink() ||
  Unexpected() ||
  Refused() => const LoadFailed(),
};
