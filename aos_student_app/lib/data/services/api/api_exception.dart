// AOS26: an error in the server's shared format:
// { error: { code, message, field, ...extra facts } }.

import '../../../domain/models/freshness.dart';
import '../../../utils/command.dart';

class ApiException implements Exception {
  const ApiException({
    required this.status,
    required this.code,
    required this.message,
    this.field,
    this.retryAfter,
  });

  /// A check the app makes itself before asking the server (empty field).
  const ApiException.invalid({required this.field, required this.message})
    : status = 400,
      code = ApiErrorCodes.required,
      retryAfter = null;

  /// No answer from the server (no internet, server asleep).
  const ApiException.offline()
    : status = 0,
      code = ApiErrorCodes.offline,
      message = offlineErrorMessage,
      field = null,
      retryAfter = null;

  /// No app on the phone can open the link.
  const ApiException.cantOpenLink({required String instead})
    : status = 0,
      code = 'CANT_OPEN_LINK',
      message = "That didn't open. $instead",
      field = null,
      retryAfter = null;

  final int status;
  final String code;
  final String message;
  final String? field;

  /// How long the login stays locked (L-3), or null.
  final Duration? retryAfter;

  /// The saved login no longer works: show the login page again.
  bool get endsLogin => const {
    ApiErrorCodes.sessionExpired,
    ApiErrorCodes.notLoggedIn,
    ApiErrorCodes.studentArchived,
    ApiErrorCodes.loginPaused,
  }.contains(code);

  /// The test or exam is over: no answer counts any more.
  bool get isHandedIn => const {
    ApiErrorCodes.alreadyHandedIn,
    ApiErrorCodes.examSubmitted,
    ApiErrorCodes.timeUp,
  }.contains(code);

  @override
  String toString() => 'ApiException($status $code: $message)';
}

/// What a page says when loading failed with [error].
Freshness whyNotLoaded(Exception error) => switch (error) {
  ApiException(code: ApiErrorCodes.offline) => const Offline(),
  ApiException(code: ApiErrorCodes.onlyRunningTest, :final message) => Shut(message),
  _ => const LoadFailed(),
};

/// Error codes the app reacts to. The server's `message` is always the words
/// shown; these codes only pick a special screen state.
abstract final class ApiErrorCodes {
  static const offline = 'OFFLINE';
  static const required = 'REQUIRED';
  static const badAnswer = 'BAD_ANSWER';
  static const serverError = 'SERVER_ERROR';
  static const sessionExpired = 'SESSION_EXPIRED';
  static const notLoggedIn = 'NOT_LOGGED_IN';
  static const wrongLogin = 'WRONG_LOGIN';
  static const locked = 'ACCOUNT_LOCKED';
  static const studentArchived = 'STUDENT_ARCHIVED';
  static const loginPaused = 'LOGIN_PAUSED';
  static const onlyRunningTest = 'ONLY_RUNNING_TEST';
  static const alreadyHandedIn = 'ALREADY_HANDED_IN';
  static const examSubmitted = 'SUBMITTED';
  static const timeUp = 'TIME_UP';
  static const testMoved = 'TEST_MOVED';
}
