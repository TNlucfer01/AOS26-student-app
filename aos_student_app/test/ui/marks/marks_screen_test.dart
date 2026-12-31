// AOS26: old marks and every question of a test (T-12 to T-14, ticket #12),
// the whole app on the fake server.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/models/fake_tests.dart';

void main() {
  late FakeServices services;
  late FakePaper paper;

  /// A finished test with a right, a wrong and a skipped sum.
  setUp(() {
    services = FakeServices();
    paper = FakePaper('Weekly 14', [
      (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72),
      (type: 'multiply', numbers: [34, 7], answer: 238),
      (type: 'add_sub', numbers: [2.5, -4], answer: -1.5),
    ])..answers.addAll({1: 72, 2: 228});
    services.api.students.first
      ..finished = [fakeFinished(3, 'Weekly 14', score: 1), fakeMissed(4, 'Monthly Nov')]
      ..papers[3] = paper;
  });

  Future<void> openMarks(WidgetTester tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tapVisible(tester, const Key('finished-test-3'));
  }

  Future<void> openQuestions(WidgetTester tester) async {
    await openMarks(tester);
    await tapVisible(tester, const Key('every-question'));
  }

  Finder inRow(int number, Finder what) =>
      find.descendant(of: find.byKey(Key('question-$number')), matching: what);

  /// What a screen reader says for the row.
  String spoken(WidgetTester tester, int number) =>
      tester.getSemantics(find.byKey(Key('question-$number'))).label;

  testWidgets('a finished test opens its marks', (tester) async {
    await openMarks(tester);
    expect(find.text('Taken 18 Dec'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('33.3% right · took 8 min 48 sec'), findsOneWidget);
    for (final words in ['right', 'wrong', 'skipped']) {
      final count = find.byKey(Key('count-$words'));
      expect(find.descendant(of: count, matching: find.text('1')), findsOneWidget);
    }
    expect(find.textContaining('Rank'), findsNothing);
    await tapVisible(tester, const Key('marks-done'));
    expect(find.text('Hi, Anu'), findsOneWidget);
  });

  testWidgets('before the end: right, wrong or skipped, and when the answers show', (tester) async {
    paper.answersExpectedAt = DateTime.utc(2026, 11, 30, 14, 30);
    await openQuestions(tester);
    expect(
      find.text(
        'Right answers show here when everyone has finished, soon after 8:00 pm on 30 Nov.',
      ),
      findsOneWidget,
    );
    expect(inRow(1, find.text('45 + 12 − 8 + 23')), findsOneWidget);
    expect(inRow(1, find.text('You wrote 72')), findsOneWidget);
    expect(spoken(tester, 1), contains('right'));
    expect(inRow(2, find.text('34 × 7')), findsOneWidget);
    expect(inRow(2, find.text('You wrote 228')), findsOneWidget);
    expect(spoken(tester, 2), contains('wrong'));
    expect(inRow(3, find.text('2.5 − 4')), findsOneWidget);
    expect(inRow(3, find.text('Skipped')), findsOneWidget);
    expect(find.textContaining('Right answer: '), findsNothing);
  });

  testWidgets('after the end the right answers show', (tester) async {
    paper.answersOpen = true;
    await openQuestions(tester);
    expect(find.textContaining('Right answers show here'), findsNothing);
    // The right one is what the student wrote.
    expect(inRow(1, find.textContaining('Right answer: ')), findsNothing);
    expect(inRow(2, find.text('Right answer: 238')), findsOneWidget);
    expect(inRow(3, find.text('Right answer: −1.5')), findsOneWidget);
  });

  testWidgets('the right answers come without leaving the page', (tester) async {
    await openQuestions(tester);
    paper.answersOpen = true;
    sleepAndWake(tester);
    await tester.pumpAndSettle();
    expect(inRow(2, find.text('Right answer: 238')), findsOneWidget);

    // Or pulled down.
    paper.answersOpen = false;
    await pullDown(tester, find.text('34 × 7'));
    expect(find.textContaining('Right answers show here'), findsOneWidget);
  });

  testWidgets('an old test with no saved questions says so', (tester) async {
    paper.questions.clear();
    paper.answers.clear();
    services.api.students.first.papers[3] = paper;
    await openQuestions(tester);
    expect(find.text('The sums of this test were not kept.'), findsOneWidget);
  });

  testWidgets('Wrong and Skipped show only those', (tester) async {
    await openQuestions(tester);
    expect(find.text('All (3)'), findsOneWidget);
    await tapVisible(tester, const Key('show-wrong'));
    expect(find.byKey(const Key('question-1')), findsNothing);
    expect(find.byKey(const Key('question-2')), findsOneWidget);
    await tapVisible(tester, const Key('show-skipped'));
    expect(find.byKey(const Key('question-2')), findsNothing);
    expect(find.byKey(const Key('question-3')), findsOneWidget);
  });

  testWidgets('nothing wrong: Wrong says so', (tester) async {
    paper.answers[2] = 238;
    await openQuestions(tester);
    await tapVisible(tester, const Key('show-wrong'));
    expect(find.text('Nothing wrong. Every sum you answered is right.'), findsOneWidget);
  });

  testWidgets('no internet: Try again', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.api.offline = true;
    await tapVisible(tester, const Key('finished-test-3'));
    expect(find.text("No internet"), findsOneWidget);
    services.api.offline = false;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('a Missed test has no marks to open', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tester.tap(find.text('Tests').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, const Key('finished-test-4'));
    expect(find.text('Finished'), findsOneWidget); // still on the Tests tab
  });

  testWidgets('no internet later: it stays, and says that it may be old', (tester) async {
    await openQuestions(tester);
    services.api.offline = true;
    await pullDown(tester, find.text('34 × 7'));
    expect(find.text('34 × 7'), findsOneWidget);
    expect(find.textContaining("No internet. Last updated a moment ago."), findsOneWidget);
    await pressBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('1/3'), findsOneWidget);
    expect(find.textContaining("No internet."), findsOneWidget);
  });
}
