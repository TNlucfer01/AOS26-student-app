// AOS26: turns an error in the server's shared format,
// { error: { code, message, field, ...extra facts } }, into one of the app's own.

import '../../../domain/models/app_error.dart';

AppError readError(Map<String, dynamic> error) {
  // Not our words when it isn't text, such as a proxy's list of them.
  final message = switch (error['message']) {
    final String words => words,
    _ => defaultErrorMessage,
  };
  return switch (error['code']) {
    ApiErrorCodes.sessionExpired ||
    ApiErrorCodes.notLoggedIn ||
    ApiErrorCodes.studentArchived ||
    ApiErrorCodes.notApproved ||
    ApiErrorCodes.loginPaused => LoginEnded(message),
    ApiErrorCodes.onlyRunningTest => ShutForNow(message),
    ApiErrorCodes.wrongLogin => WrongLogin(message),
    ApiErrorCodes.locked => LoginLocked(
      message,
      wait: switch (error['retryAfterSeconds']) {
        final num seconds => Duration(seconds: seconds.ceil()),
        _ => null,
      },
    ),
    ApiErrorCodes.testMoved => TestMoved(message),
    ApiErrorCodes.alreadyHandedIn ||
    ApiErrorCodes.examSubmitted ||
    ApiErrorCodes.timeUp => TestOver(message),
    // No code: not our server, such as a proxy.
    null || ApiErrorCodes.serverError => ServerTrouble(message),
    _ => switch (error['field']) {
      final String field => WrongField(field, message),
      _ => Refused(message, forGood: ApiErrorCodes.forGood.contains(error['code'])),
    },
  };
}

/// The server's codes the app reacts to.
abstract final class ApiErrorCodes {
  static const serverError = 'SERVER_ERROR';
  static const sessionExpired = 'SESSION_EXPIRED';
  static const notLoggedIn = 'NOT_LOGGED_IN';
  static const wrongLogin = 'WRONG_LOGIN';
  static const locked = 'ACCOUNT_LOCKED';
  static const studentArchived = 'STUDENT_ARCHIVED';
  static const notApproved = 'NOT_APPROVED';
  static const loginPaused = 'LOGIN_PAUSED';
  static const onlyRunningTest = 'ONLY_RUNNING_TEST';
  static const alreadyHandedIn = 'ALREADY_HANDED_IN';
  static const examSubmitted = 'SUBMITTED';
  static const timeUp = 'TIME_UP';
  static const testMoved = 'TEST_MOVED';

  /// Sending the same again gets the same answer.
  static const forGood = {
    'NOT_FOUND',
    'NOT_STARTED',
    'ALREADY_ANSWERED',
    'FORBIDDEN',
    'TEST_ENDED',
  };
}
