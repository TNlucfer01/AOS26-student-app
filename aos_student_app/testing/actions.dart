// AOS26: steps many widget tests share.

import 'package:aos_student_app/ui/core/ui/settled_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> logIn(WidgetTester tester, String rollNumber, String password) async {
  await tester.enterText(find.byKey(const Key('login-roll-number')), rollNumber);
  await tester.enterText(find.byKey(const Key('login-password')), password);
  await tester.pump(); // typing can bring a greyed-out Log in back
  await tapVisible(tester, const Key('login-submit'));
}

/// Logs in as the first fake student (Anu Kumar, Level 2).
Future<void> logInAsAnu(WidgetTester tester) => logIn(tester, 'AB10042', 'anu password');

/// From Home, through Profile.
Future<void> logOut(WidgetTester tester) async {
  await tapVisible(tester, const Key('profile'));
  await tapVisible(tester, const Key('logout'));
  await tapVisible(tester, const Key('logout-yes'));
}

/// Scrolls to the button with [key] and taps it.
Future<void> tapVisible(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

/// Types [answer] on the number pad and presses Save & next.
Future<void> answerSum(WidgetTester tester, String answer) async {
  for (final key in answer.split('')) {
    await tester.tap(find.byKey(Key('key-$key')));
  }
  await tester.pump();
  await tester.tap(find.byKey(const Key('save-next')));
  await settle(tester);
}

/// Opens test [id] from Home and presses Start test.
Future<void> startTest(WidgetTester tester, int id) async {
  await tapVisible(tester, Key('open-test-$id'));
  await press(tester, 'start-test');
}

/// Lets the fake server answer. With the test's timer running, pumpAndSettle
/// would go on until the time is up.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

/// A tap after this is no double tap.
const afterDoubleTap = SettledButton.settles;

/// Until a page that was pushed or closed is in its place.
const _pageMoves = Duration(milliseconds: 500);

/// Presses the button with [key] while a test runs, slower than a double tap.
Future<void> press(WidgetTester tester, String key) async {
  await tester.pump(afterDoubleTap);
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pump();
  await tester.tap(find.byKey(Key(key)));
  await settle(tester);
}

/// Presses Continue test for test [id] on Home, which counts down, so
/// pumpAndSettle can't be used.
Future<void> continueTest(WidgetTester tester, int id) async {
  await tester.tap(find.byKey(Key('continue-test-$id')));
  await tester.pump();
  await tester.pump(_pageMoves);
  await settle(tester);
}

/// On the page of an exam: Start exam or Continue exam, until the first sum.
Future<void> startExam(WidgetTester tester) async {
  await press(tester, 'start-exam');
  await tester.pump(_pageMoves);
  await settle(tester);
}

/// Pulls the page down at [onPage], which loads it again.
Future<void> pullDown(WidgetTester tester, Finder onPage) async {
  await tester.fling(onPage, const Offset(0, 400), 1000);
  await tester.pumpAndSettle();
}

/// The phone's back button.
Future<void> pressBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester);
}

/// The phone's back button, then Leave.
Future<void> leaveTest(WidgetTester tester) async {
  await pressBack(tester);
  await tester.tap(find.byKey(const Key('leave')));
  await tester.pump();
  await tester.pump(_pageMoves);
  await settle(tester);
}

/// The phone sleeps, or shows another app, and then the family comes back.
void sleepAndWake(WidgetTester tester) {
  for (final state in const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
}

/// The phone every screen is drawn on.
const designPhone = Size(390, 844);

/// A small phone with very large letters, until the test ends.
void useSmallPhone(WidgetTester tester) => usePhone(tester, const Size(320, 568), letters: 2);

void usePhone(WidgetTester tester, Size size, {required double letters}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = letters;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}
