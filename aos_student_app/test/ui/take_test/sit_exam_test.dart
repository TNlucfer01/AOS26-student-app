// AOS26: sitting an exam (C-3 to C-5, S-9, S-10, ticket #24), the whole app on
// the fake server. What it shares with a test is in take_test_screen_test.dart.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/models/fake_competitions.dart';
import '../../../testing/models/fake_student.dart';
import '../../../testing/models/fake_tests.dart';

const _add = (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72);

void main() {
  late FakeServices services;
  late FakeStudent anu;
  late FakePaper paper;

  setUp(() {
    services = FakeServices();
    anu = services.api.students.first;
    anu.competitions = [fakeCompetition(9, 'State Open 2027', state: 'open')];
    paper = anu.examPapers[9] = FakePaper('State Open 2027', [_add, _add, _add], secondsLeft: 300);
  });

  Future<void> openExamPage(WidgetTester tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tapVisible(tester, const Key('go-to-exam'));
  }

  Future<void> startExam(WidgetTester tester) async {
    await openExamPage(tester);
    await tester.tap(find.byKey(const Key('start-exam')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
  }

  testWidgets('the page before it says how it works; then sums, Skip and hand in', (tester) async {
    await openExamPage(tester);
    expect(find.text('Your slot is open'), findsOneWidget);
    expect(
      find.text('Stay online. Only answers that reach us before the time ends count.'),
      findsOneWidget,
    );
    expect(paper.starts, 0);
    await tester.tap(find.byKey(const Key('start-exam')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);

    expect(find.text('1 of 3'), findsOneWidget);
    await answerSum(tester, '72');
    await press(tester, 'skip');
    await answerSum(tester, '5');
    expect(find.text('2 answered · 1 skipped'), findsOneWidget);
    await press(tester, 'skipped-2');
    await answerSum(tester, '72');
    expect(find.text('All 3 answered'), findsOneWidget);
    expect(paper.answers, {1: 72, 2: 72, 3: 5});

    anu.competitions = [fakeCompetition(9, 'State Open 2027', state: 'handed_in')];
    await press(tester, 'hand-in');
    await tester.pumpAndSettle();
    expect(find.text('Exam handed in'), findsOneWidget);
    expect(find.textContaining('when Markitech releases the results'), findsOneWidget);
    expect(find.textContaining('marks as soon'), findsNothing);
    await tapVisible(tester, const Key('exam-done'));
    expect(find.byKey(const Key('start-exam')), findsNothing);
    expect(find.text('Handed in'), findsOneWidget);
  });

  testWidgets('leaving keeps the timer running; Continue goes on', (tester) async {
    await startExam(tester);
    await answerSum(tester, '72');
    await pressBack(tester);
    expect(find.text('Leave the exam?'), findsOneWidget);
    anu.competitions = [
      fakeCompetition(9, 'State Open 2027', state: 'open', fullTime: false, started: true),
    ];
    await tester.tap(find.byKey(const Key('leave')));
    await tester.pumpAndSettle();
    await tester.fling(find.text('How it works'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Continue exam'), findsOneWidget);
    await tester.tap(find.byKey(const Key('start-exam')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    expect(find.text('2 of 3'), findsOneWidget);
  });

  testWidgets('offline: answers that arrive after the time do not count, and it says so', (
    tester,
  ) async {
    await startExam(tester);
    await answerSum(tester, '72');
    services.api.offline = true;
    await answerSum(tester, '72');
    expect(find.text('No internet. Get back online.'), findsOneWidget);
    expect(find.textContaining('10 minutes'), findsNothing);

    await tester.pump(const Duration(seconds: 301));
    await settle(tester);
    expect(find.text("Time's up"), findsOneWidget);
    expect(find.textContaining('10 minutes'), findsNothing);
    paper
      ..handedIn = true
      ..timeUp = true;
    services.api.offline = false;
    await tester.pump(const Duration(seconds: 11));
    await settle(tester);
    expect(find.text('Every answer that reached us in time counts.'), findsOneWidget);
    expect(paper.answers, {1: 72});
    expect(services.unsent.texts.values, everyElement(anyOf(isNull, '[]')));
    await press(tester, 'see-marks');
    expect(find.text('Exam handed in'), findsOneWidget);
  });

  testWidgets('handed in without internet: it is sent when the internet is back in time', (
    tester,
  ) async {
    await startExam(tester);
    for (var i = 0; i < 3; i++) {
      await answerSum(tester, '72');
    }
    services.api.offline = true;
    await press(tester, 'hand-in');
    expect(find.textContaining('Get back online before the time ends'), findsOneWidget);
    services.api.offline = false;
    await tester.pump(const Duration(seconds: 11));
    await settle(tester);
    expect(find.text('Exam handed in'), findsOneWidget);
    expect(paper.handedIn, isTrue);
  });

  testWidgets('the exam moved to another phone', (tester) async {
    await startExam(tester);
    paper.phoneKey = 'another phone';
    await answerSum(tester, '72');
    expect(find.text('Your exam moved to another phone'), findsOneWidget);
    await press(tester, 'continue-here');
    expect(find.text('1 of 3'), findsOneWidget);
  });

  testWidgets('the slot closed meanwhile: the server says no', (tester) async {
    anu.examPapers.clear();
    await startExam(tester);
    expect(find.text('Your slot is not open now.'), findsOneWidget);
  });

  testWidgets('an exam and a test with the same number stay apart', (tester) async {
    anu.toTake = [fakeToTake(9, 'Weekly 15')];
    final weekly = anu.papers[9] = FakePaper('Weekly 15', [_add]);
    await startExam(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    await leaveTest(tester);
    services.api.offline = false;
    await tester.pump(const Duration(seconds: 11));
    await settle(tester);
    expect(paper.answers, {1: 72});
    expect(weekly.answers, isEmpty);
  });
}
