// AOS26: phone alerts (ticket #20), the whole app on the fake server and a
// fake Firebase.

import 'dart:async';

import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/models/fake_messages.dart';
import '../../../testing/models/fake_student.dart';
import '../../../testing/models/fake_tests.dart';

void main() {
  late FakeServices services;
  late FakeStudent anu;
  late FakeStudent ravi;

  setUp(() {
    services = FakeServices();
    [anu, ravi, ...] = services.api.students;
    anu.messages = [
      fakeMessage(1, 'Weekly 15 is ready', testId: 7),
      fakeMessage(2, 'Weekly 14 is ready'),
    ];
  });

  Future<void> logInAsRavi(WidgetTester tester) => logIn(tester, 'AB10043', 'ravi password');

  /// The student whose alerts reach this phone, or null.
  int? alertsHere() => services.api.phones[services.alerts.live];

  Future<void> comeBack(WidgetTester tester) async {
    sleepAndWake(tester);
    await tester.pumpAndSettle();
  }

  Future<void> pressAlert(WidgetTester tester, int id) async {
    services.alerts.press(id);
    await tester.pumpAndSettle();
  }

  final message1 = find.textContaining('Hello,\n\n');

  testWidgets('login asks for permission and turns this phone on', (tester) async {
    await pumpStudentApp(tester, services);
    expect(services.alerts.timesAsked, 0); // not before we know who it is for
    await logInAsAnu(tester);
    expect(services.alerts.timesAsked, 1);
    expect(alertsHere(), anu.id);
  });

  testWidgets('without Google on the phone the app and its messages still work', (tester) async {
    services.alerts.broken = true;
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(services.api.phones, isEmpty);
    await tapVisible(tester, const Key('messages'));
    expect(find.text('Weekly 15 is ready'), findsOneWidget);
  });

  testWidgets('no internet at login: the phone is turned on when the family comes back', (
    tester,
  ) async {
    services.alerts.broken = true;
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.alerts.broken = false;
    await comeBack(tester);
    expect(alertsHere(), anu.id);
  });

  testWidgets('Log out stops alerts, and the next child gets their own', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await logOut(tester);
    expect(alertsHere(), isNull);
    await logInAsRavi(tester);
    expect(alertsHere(), ravi.id);
  });

  testWidgets('Log out without internet: alerts stop as soon as there is', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.alerts
      ..broken = true
      ..shown = 2;
    await logOut(tester);
    expect(services.alerts.shown, 0); // the next child must not see them
    expect(alertsHere(), anu.id); // nothing can be done without internet
    services.alerts.broken = false;
    await reopenStudentApp(tester, services);
    expect(alertsHere(), isNull);
  });

  testWidgets('Log out without internet, then another child: the phone moves', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.alerts.broken = true;
    await logOut(tester);
    services.alerts.broken = false;
    await logInAsRavi(tester);
    expect(alertsHere(), ravi.id);
  });

  testWidgets('a slow Log out never turns off the next child', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    final held = services.alerts.endHeld = Completer<void>();
    await logOut(tester);
    await logInAsRavi(tester);
    held.complete();
    await tester.pumpAndSettle();
    expect(alertsHere(), ravi.id);
  });

  testWidgets('a login the server ended stops alerts too', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    anu.archived = true;
    await comeBack(tester);
    expect(find.byKey(const Key('login-submit')), findsOneWidget);
    expect(alertsHere(), isNull);
  });

  testWidgets('pressing an alert opens its message and marks it as Seen', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    // Sent after the list was loaded.
    anu.messages = [fakeMessage(3, 'Weekly 16 is ready'), ...anu.messages];
    await pressAlert(tester, 3);
    expect(find.text('Weekly 16 is ready'), findsOneWidget);
    expect(message1, findsOneWidget);
    expect(anu.opened, [3]);
    await pressBack(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bottom-tabs')), findsOneWidget);
  });

  group('an alert about a test opens the test itself (SD-26)', () {
    setUp(() {
      anu
        ..toTake = [fakeToTake(7, 'Weekly 15')]
        ..papers = {
          7: FakePaper('Weekly 15', [
            (type: 'add_sub', numbers: [1, 2], answer: 3),
            (type: 'add_sub', numbers: [2, 2], answer: 4),
          ]),
        };
    });

    testWidgets('on its rules, marked as Seen, and Back is Home', (tester) async {
      await pumpStudentApp(tester, services);
      await logInAsAnu(tester);
      await pressAlert(tester, 1);
      expect(find.byKey(const Key('start-test')), findsOneWidget);
      expect(anu.papers[7]!.starts, 0, reason: 'the time starts only with Start test');
      expect(anu.opened, [1]);
      await pressBack(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bottom-tabs')), findsOneWidget);
      expect(message1, findsNothing);
    });

    testWidgets('from the bell a message is still read first', (tester) async {
      await pumpStudentApp(tester, services);
      await logInAsAnu(tester);
      await tapVisible(tester, const Key('messages'));
      await tapVisible(tester, const Key('message-1'));
      expect(message1, findsOneWidget);
    });

    testWidgets('right answers ready: on the sums that were not right', (tester) async {
      final paper = anu.papers[7]!
        ..starts = 1
        ..handedIn = true
        ..answersOpen = true;
      paper.answers[1] = 9;
      paper.answers[2] = 4;
      anu.messages = [
        fakeMessage(5, 'Weekly 15: the right answers are ready', kind: 'answers', testId: 7),
      ];
      await pumpStudentApp(tester, services);
      await logInAsAnu(tester);
      await pressAlert(tester, 5);
      expect(find.byKey(const Key('question-1')), findsOneWidget);
      expect(find.byKey(const Key('question-2')), findsNothing);
      expect(find.text('Right answer: 3'), findsOneWidget);
      await tapVisible(tester, const Key('show-all'));
      expect(find.byKey(const Key('question-2')), findsOneWidget);
    });
  });

  testWidgets('pressing an alert opens the closed app on its message', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.alerts.openedBy = 2;
    await reopenStudentApp(tester, services);
    expect(find.text('Weekly 14 is ready'), findsOneWidget);
    expect(anu.opened, [2]);
  });

  testWidgets('opened by an alert without internet: the message comes after Try again', (
    tester,
  ) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.store.texts.remove(LastLoadedStorageService.name);
    services.api.offline = true;
    services.alerts.openedBy = 2;
    await reopenStudentApp(tester, services);
    services.api.offline = false;
    await tapVisible(tester, const Key('offline-retry'));
    expect(find.text('Weekly 14 is ready'), findsOneWidget);
  });

  testWidgets('an alert pressed while logged out opens nothing for the next child', (tester) async {
    await pumpStudentApp(tester, services);
    await pressAlert(tester, 1);
    await logInAsRavi(tester);
    expect(find.byKey(const Key('bottom-tabs')), findsOneWidget);
    expect(message1, findsNothing);
  });

  testWidgets("an alert left from another child says the message isn't here", (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsRavi(tester);
    await pressAlert(tester, 1);
    expect(find.text("This message isn't here"), findsOneWidget);
    expect(find.text('Weekly 15 is ready'), findsNothing);
  });

  testWidgets('an alert pressed in a running test does not cover the test', (tester) async {
    anu
      ..toTake = [fakeToTake(7, 'Weekly 15')]
      ..papers = {
        7: FakePaper('Weekly 15', [
          (type: 'add_sub', numbers: [1, 2], answer: 3),
        ]),
      };
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tapVisible(tester, const Key('open-test-7'));
    await pressAlert(tester, 2); // on the rules it may
    expect(find.text('Weekly 14 is ready'), findsOneWidget);
    await pressBack(tester);
    await tester.pumpAndSettle();

    await press(tester, 'start-test');
    services.alerts.press(1);
    await settle(tester);
    expect(find.byKey(const Key('key-3')).hitTestable(), findsOneWidget);
    await leaveTest(tester);
    expect(find.text('1'), findsWidgets); // it waits at the bell
  });

  testWidgets('an alert that arrives with the app open updates the bell and Home', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    anu
      ..toTake = [fakeToTake(9, 'Weekly 16')]
      ..messages = [fakeMessage(3, 'Weekly 16 is ready'), ...anu.messages];
    services.alerts.arrive();
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byKey(const Key('messages')), matching: find.text('3')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('open-test-9')), findsOneWidget);
  });
}
