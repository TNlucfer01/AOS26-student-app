// AOS26: holds the login token and tells listeners when the server refuses it.
// Passed into both ApiClient and AuthRepository, so neither changes the other.

import '../../../domain/models/app_error.dart';

typedef SessionEndedListener = void Function(LoginEnded reason);

class ApiSession {
  ApiSession({this.token});

  /// The current login token, or null when logged out.
  String? token;

  final List<SessionEndedListener> _endedListeners = [];

  void addEndedListener(SessionEndedListener listener) => _endedListeners.add(listener);

  void removeEndedListener(SessionEndedListener listener) => _endedListeners.remove(listener);

  void notifyEnded(LoginEnded reason) {
    for (final listener in List.of(_endedListeners)) {
      listener(reason);
    }
  }
}
