// AOS26: Command objects for view models (Flutter app architecture guide,
// "Command" pattern).
//
// A command wraps one action a screen can start (log in, retry, log out). It
// knows whether it is running and keeps the last Result, so the screen can
// show a spinner or an error without its own bool flags, and a second tap
// while it runs does nothing.

import 'package:flutter/foundation.dart' show debugPrint;

import '../domain/models/app_error.dart';
import 'quiet_notifier.dart';
import 'result.dart';

typedef CommandAction0<T> = Future<Result<T>> Function();
typedef CommandAction1<T, A> = Future<Result<T>> Function(A argument);

abstract class Command<T> extends QuietNotifier {
  bool _running = false;
  Result<T>? _result;

  /// True while the action runs.
  bool get running => _running;

  /// The last result, or null before the first run or after [clearResult].
  Result<T>? get result => _result;

  /// The last run failed.
  bool get failed => _result is Failure<T>;

  /// The last run worked.
  bool get completed => _result is Ok<T>;

  /// What went wrong in the last run, or null.
  AppError? get error => switch (_result) {
    Failure<T>(:final error) => error,
    _ => null,
  };

  void clearResult() {
    _result = null;
    notifyListeners();
  }

  Future<void> _run(CommandAction0<T> action) async {
    if (_running) return;
    _running = true;
    _result = null;
    notifyListeners();
    try {
      _result = await action();
    } on Exception catch (e) {
      // Such as the phone's storage failing: the screen still gets an answer.
      debugPrint('A command failed: $e');
      _result = Result.failure(const Unexpected());
    } finally {
      _running = false;
      // Log in, Log out and Try again close their own screen before they end.
      notifyListeners();
    }
  }
}

/// A command with no argument.
class Command0<T> extends Command<T> {
  Command0(this._action);

  final CommandAction0<T> _action;

  Future<void> execute() => _run(_action);
}

/// A command with one argument (use a record for more than one value).
class Command1<T, A> extends Command<T> {
  Command1(this._action);

  final CommandAction1<T, A> _action;

  Future<void> execute(A argument) => _run(() => _action(argument));
}
