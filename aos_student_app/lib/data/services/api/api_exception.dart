// AOS26: an error in the server's shared format:
// { error: { code, message, field } }.

import '../../../utils/command.dart';

class ApiException implements Exception {
  const ApiException({required this.status, required this.code, required this.message, this.field});

  /// A check the app makes itself before asking the server (empty field).
  const ApiException.invalid({required this.field, required this.message})
    : status = 400,
      code = ApiErrorCodes.required;

  /// No answer from the server (no internet, server asleep).
  const ApiException.offline()
    : status = 0,
      code = ApiErrorCodes.offline,
      message = offlineErrorMessage,
      field = null;

  final int status;
  final String code;
  final String message;
  final String? field;

  /// The saved login no longer works: show the login page again.
  bool get endsLogin => const {
    ApiErrorCodes.sessionExpired,
    ApiErrorCodes.notLoggedIn,
    ApiErrorCodes.studentArchived,
  }.contains(code);

  @override
  String toString() => 'ApiException($status $code: $message)';
}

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
  static const studentArchived = 'STUDENT_ARCHIVED';
}
