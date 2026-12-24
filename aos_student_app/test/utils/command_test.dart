// AOS26: the Command pattern keeps the running state and the last result.

import 'dart:async';

import 'package:aos_student_app/domain/models/app_error.dart';
import 'package:aos_student_app/utils/command.dart';
import 'package:aos_student_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('runs, keeps the result and ignores a second run while busy', () async {
    final gate = Completer<void>();
    var runs = 0;
    final command = Command0<int>(() async {
      runs += 1;
      await gate.future;
      return const Result.ok(7);
    });

    final first = command.execute();
    expect(command.running, isTrue);
    unawaited(command.execute()); // ignored: already running
    gate.complete();
    await first;

    expect(runs, 1);
    expect(command.running, isFalse);
    expect(command.completed, isTrue);
    expect((command.result! as Ok<int>).value, 7);
  });

  test('an exception the action throws becomes the failure', () async {
    final command = Command0<void>(() async => throw Exception('storage'));
    await command.execute();
    expect(command.failed, isTrue);
    expect(command.running, isFalse);
  });

  test('may end after its screen closed', () async {
    final gate = Completer<Result<void>>();
    final command = Command0<void>(() => gate.future);
    final run = command.execute();
    command.dispose();
    gate.complete(const Result.ok(null));
    await run; // throws if it still told its listeners
  });

  test('a failure is kept as the error until cleared', () async {
    final command = Command1<void, String>((name) async => Result.failure(Refused('no $name')));
    await command.execute('login');
    expect(command.failed, isTrue);
    expect(command.error.toString(), contains('no login'));
    command.clearResult();
    expect(command.result, isNull);
  });
}
