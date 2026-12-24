// AOS26: the time left on a phone that sleeps, or whose clock is changed.

import 'package:aos_student_app/utils/countdown.dart';
import 'package:aos_student_app/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late int ended;

  Countdown start(int seconds, {DateTime? since}) {
    ended = 0;
    now = DateTime(2026, 12, 24, 17);
    phoneNow = () => now;
    addTearDown(() => phoneNow = DateTime.now);
    final countdown = Countdown(seconds, since: since, onTick: () {}, onEnd: () => ended++);
    addTearDown(countdown.stop);
    return countdown;
  }

  testWidgets('a clock set back an hour: the timer goes on', (tester) async {
    final countdown = start(60);
    now = now.subtract(const Duration(hours: 1));
    await tester.pump(const Duration(seconds: 20));
    expect(countdown.secondsLeft, 40);
  });

  testWidgets('time asleep counts, and it ends once', (tester) async {
    final countdown = start(60);
    now = now.add(const Duration(minutes: 5));
    expect(countdown.secondsLeft, 0);
    countdown.check();
    await tester.pump(const Duration(seconds: 3));
    expect(ended, 1);
  });

  testWidgets('it counts from when the server said it', (tester) async {
    expect(start(60, since: DateTime(2026, 12, 24, 16, 59, 30)).secondsLeft, 30);
  });

  testWidgets('stopped, it stays as it was', (tester) async {
    final countdown = start(60);
    await tester.pump(const Duration(seconds: 10));
    countdown.stop();
    now = now.add(const Duration(minutes: 5));
    await tester.pump(const Duration(seconds: 90));
    expect((countdown.secondsLeft, ended), (50, 0));
  });
}
