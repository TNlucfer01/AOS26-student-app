// AOS26: sitting an exam (C-3 to C-5, S-9, S-10, ticket #24), the whole app on
// the fake server. What it shares with a test is in take_test_screen_test.dart.

import 'package:aos_student_app/data/services/unsent_answers_storage_service.dart';
import 'package:aos_student_app/domain/models/running_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes/services/fake_api_client.dart';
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

  Future<void> openExam(WidgetTester tester) async {
    await openExamPage(tester);
    await startExam(tester);
  }

  testWidgets('a double tap on the page before does not start the ranked timer', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tester.tap(find.byKey(const Key('go-to-exam')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('start-exam')), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(paper.starts, 0);
  });

  testWidgets('the page before it says how it works; then sums, Skip and hand in', (tester) async {
    await openExamPage(tester);
    expect(find.text('Your exam is open'), findsOneWidget);
    expect(
      find.text('Keep your internet on. Answers sent after the time ends get no marks.'),
      findsOneWidget,
    );
    expect(paper.starts, 0);
    await startExam(tester);

    expect(find.text('1 of 3'), findsOneWidget);
    await answerSum(tester, '72');
    await press(tester, 'skip');
    await answerSum(tester, '5');
    expect(find.text('2 answered · 1 skipped'), findsOneWidget);
    await press(tester, 'skipped-2');
    await answerSum(tester, '72');
    expect(find.text('All 3 answered'), findsOneWidget);
    expect(paper.answers, {1: 72, 2: 72, 3: 5});

    await press(tester, 'hand-in');
    await tester.pumpAndSettle();
    expect(find.text('Exam submitted'), findsOneWidget);
    expect(find.textContaining('when the results are out'), findsOneWidget);
    expect(find.textContaining('marks as soon'), findsNothing);
    await tapVisible(tester, const Key('exam-done'));
    expect(find.byKey(const Key('start-exam')), findsNothing);
    expect(find.text('Submitted'), findsOneWidget);
  });

  testWidgets('leaving keeps the timer running; Continue goes on', (tester) async {
    await openExam(tester);
    await answerSum(tester, '72');
    await pressBack(tester);
    expect(find.text('Leave the exam?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('leave')));
    await tester.pumpAndSettle();
    expect(find.text('Continue exam'), findsOneWidget);
    await startExam(tester);
    expect(find.text('2 of 3'), findsOneWidget);
  });

  testWidgets('offline: answers that arrive after the time do not count, and it says so', (
    tester,
  ) async {
    await openExam(tester);
    await answerSum(tester, '72');
    services.api.offline = true;
    await answerSum(tester, '72');
    expect(find.textContaining('No internet. Connect again'), findsOneWidget);
    expect(find.textContaining('10 minutes'), findsNothing);

    await tester.pump(const Duration(seconds: 301));
    await settle(tester);
    expect(find.text("Time's up"), findsOneWidget);
    expect(find.textContaining('10 minutes'), findsNothing);
    paper.runOut();
    services.api.offline = false;
    await tester.pump(const Duration(seconds: 11));
    await settle(tester);
    expect(
      find.text('1 answer arrived after the exam was submitted, so it gets no marks.'),
      findsOneWidget,
    );
    expect(paper.answers, {1: 72});
    expect([
      for (final kind in SittingKind.values)
        services.store.texts[UnsentAnswersStorageService.nameOf(kind)],
    ], everyElement(anyOf(isNull, '[]')));
    await press(tester, 'see-marks');
    expect(find.text('Exam submitted'), findsOneWidget);
  });

  testWidgets('no internet on a small phone: it still says when to connect', (tester) async {
    await openExam(tester);
    useSmallPhone(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    expect(find.text('No internet. Connect before the time ends.'), findsOneWidget);
  });

  testWidgets('handed in without internet: it is sent when the internet is back in time', (
    tester,
  ) async {
    await openExam(tester);
    for (var i = 0; i < 3; i++) {
      await answerSum(tester, '72');
    }
    services.api.offline = true;
    await press(tester, 'hand-in');
    expect(find.textContaining('Connect to the internet before the time ends'), findsOneWidget);
    services.api.offline = false;
    await tester.pump(const Duration(seconds: 11));
    await settle(tester);
    expect(find.text('Exam submitted'), findsOneWidget);
    expect(paper.handedIn, isTrue);
  });

  testWidgets(
    'left while the hand-in waits: Home and its page say so; too late counts as time up',
    (tester) async {
      await openExam(tester);
      services.api.offline = true;
      for (var i = 0; i < 3; i++) {
        await answerSum(tester, '72');
      }
      await press(tester, 'hand-in');
      await tester.pump(const Duration(seconds: 301));
      await settle(tester);
      expect(find.text("Time's up"), findsOneWidget);
      await press(tester, 'see-marks');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('start-exam')), findsNothing);
      expect(find.textContaining('Your answers are not sent yet'), findsOneWidget);
      await pressBack(tester);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('go-to-exam')), findsNothing);
      paper.runOut();
      services.api.offline = false;
      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Competitions'));
      await tester.pumpAndSettle();
      expect(find.text('Waiting for results'), findsOneWidget);
    },
  );

  testWidgets('a brother in the same Competition, on the same phone', (tester) async {
    final ravi = services.api.students.last
      ..competitions = [fakeCompetition(9, 'State Open 2027', state: 'open')];
    final ravis = ravi.examPapers[9] = FakePaper('State Open 2027', [_add, _add]);
    await openExam(tester);
    // Anu's answer comes too late, and one more waits when Anu logs out.
    paper.handedIn = true;
    await answerSum(tester, '72');
    await tester.pumpAndSettle();
    await tapVisible(tester, const Key('exam-done'));
    await pressBack(tester);
    await tester.pumpAndSettle();
    await logOut(tester);
    await logIn(tester, ravi.rollNumber, ravi.password);
    await tapVisible(tester, const Key('go-to-exam'));
    await startExam(tester);
    expect(find.text('1 of 2'), findsOneWidget);
    expect(ravis.handedIn, isFalse);
    await answerSum(tester, '72');
    expect(ravis.answers, {1: 72});
  });

  testWidgets('the exam moved to another phone', (tester) async {
    await openExam(tester);
    paper.phoneKey = 'another phone';
    await answerSum(tester, '72');
    expect(find.text('This exam was opened on another phone'), findsOneWidget);
    await press(tester, 'continue-here');
    expect(find.text('1 of 3'), findsOneWidget);
  });

  testWidgets('the slot closed meanwhile: the server says no', (tester) async {
    anu.examPapers.clear();
    await openExam(tester);
    expect(find.text('Your exam is not open now.'), findsOneWidget);
  });

  testWidgets('an exam and a test with the same number stay apart', (tester) async {
    anu.toTake = [fakeToTake(9, 'Weekly 15')];
    final weekly = anu.papers[9] = FakePaper('Weekly 15', [_add]);
    await openExam(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    await leaveTest(tester);
    services.api.offline = false;
    await tester.pump(const Duration(seconds: 11));
    await settle(tester);
    expect(paper.answers, {1: 72});
    expect(weekly.answers, isEmpty);
  });

  testWidgets('handed in without internet: the Competitions tab says it waits', (tester) async {
    await openExam(tester);
    services.api.offline = true;
    for (var i = 0; i < 3; i++) {
      await answerSum(tester, '72');
    }
    await press(tester, 'hand-in');
    await tapVisible(tester, const Key('waiting-done'));
    await pressBack(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Competitions'));
    await tester.pumpAndSettle();
    expect(find.text('Not sent yet'), findsOneWidget);
    expect(find.text('Open now'), findsNothing);
  });

  testWidgets('the answer to Hand in is lost: it is sent again, and counts once', (tester) async {
    await openExam(tester);
    for (var i = 0; i < 3; i++) {
      await answerSum(tester, '72');
    }
    final handIn = services.api.on(Call.handIn)..fault = Fault.lost;
    await press(tester, 'hand-in');
    expect(paper.handedIn, isTrue);
    expect(find.textContaining('Connect to the internet before the time ends'), findsOneWidget);
    handIn.fault = null;
    await tester.pump(const Duration(seconds: 11));
    await settle(tester);
    expect(find.text('Exam submitted'), findsOneWidget);
  });
}
