// AOS26: everything that can go wrong, in the app's own words. The server's
// codes become one of these in data/services/api/api_errors.dart, so no page
// knows a code.

/// When there are no better words.
const defaultErrorMessage = 'Something went wrong. Please try again.';

/// When the server can't be reached at all.
const offlineErrorMessage = "Can't reach Abacus Online. Check your internet and try again.";

sealed class AppError implements Exception {
  const AppError(this.message);

  /// The words to show; for a refusal they are the server's.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No answer from the server (no internet, server asleep).
class NoInternet extends AppError {
  const NoInternet() : super(offlineErrorMessage);
}

/// The server failed, or its answer can't be read. Later it may work.
class ServerTrouble extends AppError {
  const ServerTrouble(super.message);
}

/// The saved login no longer works: show the login page again.
class LoginEnded extends AppError {
  const LoginEnded(super.message);
}

/// The academy's login is paused, so this page is shut now.
class ShutForNow extends AppError {
  const ShutForNow(super.message);
}

class WrongLogin extends AppError {
  const WrongLogin(super.message);
}

/// 5 wrong passwords in a row (L-3).
class LoginLocked extends AppError {
  const LoginLocked(super.message, {this.wait});

  /// How long, or null when the server doesn't say.
  final Duration? wait;
}

/// One box of a form is empty or wrong.
class WrongField extends AppError {
  const WrongField(this.field, super.message);

  final String field;
}

/// Another phone holds the test or exam now (SD-11).
class TestMoved extends AppError {
  const TestMoved([super.message = 'This test was opened on another phone.']);
}

/// The test or exam is over: no answer counts any more.
class TestOver extends AppError {
  const TestOver(super.message);
}

/// No app on the phone can open the link.
class CantOpenLink extends AppError {
  const CantOpenLink({required String instead}) : super("That didn't open. $instead");
}

/// Something on the phone itself failed, such as its storage.
class Unexpected extends AppError {
  const Unexpected() : super(defaultErrorMessage);
}

/// The server said no for another reason.
class Refused extends AppError {
  const Refused(super.message, {this.forGood = false});

  /// The app knows this reason, and asking again can't help. Otherwise a newer
  /// server may say it, so nothing is thrown away because of it.
  final bool forGood;
}
