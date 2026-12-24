// AOS26: a paid exam while the academy's login is paused (ticket #25, SD-10):
// the whole app on the fake server.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/models/fake_competitions.dart';
import '../../../testing/models/fake_messages.dart';
import '../../../testing/models/fake_student.dart';
import '../../../testing/models/fake_tests.dart';

const _only = "Your academy's login is paused. Today it opens only for your exam.";

void main() {
  late FakeServices services;
  late FakeStudent anu;

  setUp(() {
    services = FakeServices();
    anu = services.api.students.first
      ..loginPaused = true
      ..competitions = [
        fakeCompetition(9, 'State Open 2027', state: 'open'),
        fakeCompetition(10, 'Next Open', state: 'coming'),
      ];
  });

  testWidgets('on the exam day: log in, sit it, and nothing else', (tester) async {
    anu.examToday = 9;
    final paper = anu.examPapers[9] = FakePaper('State Open 2027', [
      (type: 'add_sub', numbers: [45, 27], answer: 72),
    ]);
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text(_only), findsOneWidget);

    // Every tab says why, and so does a page that is shut.
    for (final tab in ['Tests', 'Progress']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(find.text(_only), findsOneWidget, reason: tab);
    }
    await tester.tap(find.text('Competitions').last);
    await tester.pumpAndSettle();
    expect(find.text('State Open 2027'), findsOneWidget);
    expect(find.text('Next Open'), findsOneWidget, reason: 'still there to see');
    expect(find.text(_only), findsOneWidget);
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, const Key('messages'));
    expect(find.text(_only), findsOneWidget);
    expect(find.text("That didn't load"), findsNothing);
    await pressBack(tester);
    await tester.pumpAndSettle();

    await tapVisible(tester, const Key('go-to-exam'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('start-exam')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    await answerSum(tester, '72');
    await press(tester, 'hand-in');
    await tester.pumpAndSettle();
    expect(find.text('Exam handed in'), findsOneWidget);
    expect(paper.handedIn, isTrue);
  });

  testWidgets('the pause starts while the app is open: a list already loaded says why', (
    tester,
  ) async {
    anu.loginPaused = false;
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    anu
      ..loginPaused = true
      ..examToday = 9;
    await tapVisible(tester, const Key('messages'));
    expect(find.text(_only), findsOneWidget);
    expect(find.textContaining("That didn't load"), findsNothing);
  });

  testWidgets('on another day the login is shut', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(
      find.text("Your academy's login is paused. Please contact your academy."),
      findsOneWidget,
    );
  });

  testWidgets('coming back to the app while the pause starts: the list says why', (tester) async {
    anu
      ..loginPaused = false
      ..messages = [fakeMessage(1, 'Weekly 15 is ready')];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tapVisible(tester, const Key('messages'));
    anu
      ..loginPaused = true
      ..examToday = 9;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Weekly 15 is ready'), findsOneWidget);
    expect(find.text(_only), findsOneWidget);
    expect(find.textContaining("That didn't load"), findsNothing);
  });
}
