// AOS26: Messages (M-1 to M-3, ticket #18), the whole app on the fake server.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/fakes/services/fake_api_client.dart';
import '../../../testing/models/fake_messages.dart';
import '../../../testing/models/fake_student.dart';
import '../../../testing/models/fake_tests.dart';

void main() {
  late FakeServices services;
  late FakeStudent anu;

  setUp(() {
    services = FakeServices();
    anu = services.api.students.first;
  });

  Future<void> openMessages(WidgetTester tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tapVisible(tester, const Key('messages'));
  }

  Finder bell(String count) =>
      find.descendant(of: find.byKey(const Key('messages')), matching: find.text(count));

  testWidgets('the bell counts new messages on every tab, and drops when one is opened', (
    tester,
  ) async {
    anu.messages = [
      fakeMessage(1, 'Weekly 15 is ready'),
      fakeMessage(2, 'Weekly 14 is ready'),
      fakeMessage(3, 'Weekly 13 is ready', seen: true),
    ];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(bell('2'), findsOneWidget);
    await tester.tap(find.text('Tests'));
    await tester.pumpAndSettle();
    expect(bell('2'), findsOneWidget);

    await tapVisible(tester, const Key('messages'));
    expect(anu.opened, isEmpty); // the list alone marks nothing as Seen
    await tapVisible(tester, const Key('message-1'));
    expect(anu.opened, [1]);
    await pressBack(tester);
    await tester.pumpAndSettle();
    await pressBack(tester);
    await tester.pumpAndSettle();
    expect(bell('1'), findsOneWidget);
  });

  testWidgets('a message opens in full, and its button opens the test', (tester) async {
    anu
      ..toTake = [fakeToTake(7, 'Weekly 15')]
      ..messages = [
        fakeMessage(
          1,
          'Weekly 15 is ready',
          text: 'Hello,\n\nPlease take it before 18 Dec, 8:00 pm.\n\nSri Abacus Academy',
          sentAt: DateTime.utc(2026, 12, 18, 12),
          testId: 7,
        ),
      ];
    await openMessages(tester);
    expect(find.text('18 Dec'), findsOneWidget);
    // The list skips the greeting.
    expect(find.text('Please take it before 18 Dec, 8:00 pm.'), findsOneWidget);

    await tapVisible(tester, const Key('message-1'));
    expect(find.text('18 Dec, 5:30 PM'), findsOneWidget);
    expect(find.textContaining('Hello,\n\nPlease take it before'), findsOneWidget);
    await tapVisible(tester, const Key('message-open'));
    expect(find.byKey(const Key('start-test')), findsOneWidget);
  });

  testWidgets('a finished test opens its marks; a missed or removed one has no button', (
    tester,
  ) async {
    anu
      ..finished = [fakeFinished(7, 'Weekly 14'), fakeMissed(8, 'Monthly Nov')]
      ..papers = {7: FakePaper('Weekly 14', [])}
      ..messages = [
        fakeMessage(1, 'Weekly 14 is ready', testId: 7),
        fakeMessage(2, 'Monthly Nov is ready', testId: 8),
        fakeMessage(3, 'Taken back is ready'),
      ];
    await openMessages(tester);
    await tapVisible(tester, const Key('message-2'));
    expect(find.text('This test has ended.'), findsOneWidget);
    expect(find.byKey(const Key('message-open')), findsNothing);
    await pressBack(tester);
    await tester.pumpAndSettle();
    await tapVisible(tester, const Key('message-3'));
    expect(find.text("This test isn't on your list any more."), findsOneWidget);
    await pressBack(tester);
    await tester.pumpAndSettle();
    await tapVisible(tester, const Key('message-1'));
    await tester.tap(find.text('See marks'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('every-question')), findsOneWidget);
  });

  testWidgets('a double tap on Open test does not start the test', (tester) async {
    final paper = FakePaper('Weekly 15', [
      (type: 'add_sub', numbers: [1, 2], answer: 3),
    ]);
    anu
      ..toTake = [fakeToTake(7, 'Weekly 15')]
      ..papers = {7: paper}
      ..messages = [fakeMessage(1, 'Weekly 15 is ready', testId: 7)];
    await openMessages(tester);
    await tapVisible(tester, const Key('message-1'));
    await tester.tap(find.byKey(const Key('message-open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300)); // the new page is there
    await tester.tap(find.byKey(const Key('start-test')));
    await settle(tester);
    expect(paper.starts, 0);
    await press(tester, 'start-test');
    expect(paper.starts, 1);
    await leaveTest(tester);
  });

  testWidgets('a test handed in without internet, or no internet: no button', (tester) async {
    anu
      ..toTake = [fakeToTake(7, 'Weekly 15')]
      ..papers = {
        7: FakePaper('Weekly 15', [
          (type: 'add_sub', numbers: [1, 2], answer: 3),
        ]),
      }
      ..messages = [fakeMessage(1, 'Weekly 15 is ready', testId: 7)];
    await openMessages(tester);
    await tapVisible(tester, const Key('message-1'));
    services.api.offline = true;
    await reopenStudentApp(tester, services);
    services.api.offline = false;
    await tapVisible(tester, const Key('messages'));
    services.api.offline = true;
    await tapVisible(tester, const Key('message-1'));
    expect(
      find.text("You're offline. You can open the test when the internet is back."),
      findsOneWidget,
    );
    expect(find.byKey(const Key('message-open')), findsNothing);

    services.api
      ..offline = false
      ..on(Call.answer).fault = Fault.offline
      ..on(Call.handIn).fault = Fault.offline;
    await pressBack(tester);
    await tester.pumpAndSettle();
    await tapVisible(tester, const Key('message-1'));
    await tapVisible(tester, const Key('message-open'));
    await press(tester, 'start-test');
    await answerSum(tester, '3');
    await press(tester, 'hand-in');
    await tester.tap(find.byKey(const Key('waiting-done')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('message-open')), findsNothing);
    expect(
      find.textContaining('Handed in. Your answers will be sent when the internet is back.'),
      findsOneWidget,
    );
  });

  testWidgets('a promotion opens the Level history', (tester) async {
    anu.levels = [fakeLevel(2, '2026-11-05'), fakeLevel(1, '2026-06-02')];
    anu.messages = [fakeMessage(1, 'Moved up to Level 2', kind: 'level')];
    await openMessages(tester);
    await tapVisible(tester, const Key('message-1'));
    await tester.tap(find.text('See your Level'));
    await tester.pumpAndSettle();
    expect(find.text('Since 5 Nov 2026'), findsOneWidget);
    await pressBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('See your Level'), findsOneWidget);
  });

  testWidgets('a kind this app does not know still shows', (tester) async {
    anu.messages = [fakeMessage(1, 'From the future', kind: 'hologram')];
    await openMessages(tester);
    expect(find.text('Message'), findsOneWidget);
    await tapVisible(tester, const Key('message-1'));
    expect(find.text('From the future'), findsOneWidget);
    expect(find.byKey(const Key('message-open')), findsNothing);
  });

  testWidgets('none yet, loading, no internet and could not load', (tester) async {
    await openMessages(tester);
    expect(find.text('No messages yet'), findsOneWidget);

    services.api.offline = true;
    await reopenStudentApp(tester, services);
    await tapVisible(tester, const Key('messages'));
    expect(find.text("You're offline"), findsOneWidget);

    services.api
      ..offline = false
      ..on(Call.messages).fault = Fault.broken;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.text("That didn't load"), findsOneWidget);

    final held = services.api.on(Call.messages).held = Completer<void>();
    services.api.on(Call.messages).fault = null;
    anu.messages = [fakeMessage(1, 'Weekly 15 is ready')];
    await tester.tap(find.byKey(const Key('load-retry')));
    await tester.pump();
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    held.complete();
    await tester.pumpAndSettle();
    expect(find.text('Weekly 15 is ready'), findsOneWidget);
  });

  testWidgets('pulling down without internet keeps the messages and says so', (tester) async {
    anu.messages = [fakeMessage(1, 'Weekly 15 is ready')];
    await openMessages(tester);
    services.api.offline = true;
    await pullDown(tester, find.text('Weekly 15 is ready'));
    expect(find.text('Weekly 15 is ready'), findsOneWidget);
    expect(find.textContaining("You're offline"), findsOneWidget);

    // Back in the app with internet: it loaded again, so the note goes.
    services.api.offline = false;
    sleepAndWake(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining("You're offline"), findsNothing);
  });

  testWidgets('opened without internet: Seen reaches the academy later', (tester) async {
    anu.messages = [fakeMessage(1, 'Weekly 15 is ready')];
    await openMessages(tester);
    services.api.offline = true;
    await tapVisible(tester, const Key('message-1'));
    expect(anu.opened, isEmpty);
    services.api.offline = false;
    await pressBack(tester);
    await tester.pumpAndSettle();
    await pullDown(tester, find.text('Weekly 15 is ready'));
    expect(anu.opened, [1]);
  });

  testWidgets('the next child never sees the messages of the one before', (tester) async {
    anu.messages = [fakeMessage(1, 'Weekly 15 is ready')];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await logOut(tester);
    services.api.on(Call.messages).fault = Fault.broken;
    await logIn(tester, 'AB10043', 'ravi password');
    expect(bell('1'), findsNothing);
    await tapVisible(tester, const Key('messages'));
    expect(find.text('Weekly 15 is ready'), findsNothing);
  });

  testWidgets('an exam or result that is gone says why there is no button', (tester) async {
    anu.messages = [
      fakeMessage(1, 'State Open: exam details', kind: 'competition'),
      fakeMessage(2, 'State Open: results', kind: 'result'),
    ];
    await openMessages(tester);
    for (final id in [1, 2]) {
      await tapVisible(tester, Key('message-$id'));
      expect(find.byKey(const Key('message-open')), findsNothing);
      expect(find.text("You aren't in this competition any more."), findsOneWidget);
      await pressBack(tester);
      await tester.pumpAndSettle();
    }
  });
}
