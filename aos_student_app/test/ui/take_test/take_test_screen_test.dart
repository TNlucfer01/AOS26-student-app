// AOS26: taking a test (T-3 to T-6, T-9 to T-11, ticket #7), the whole app on
// the fake server.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/fakes/services/fake_api_client.dart';
import '../../../testing/models/fake_student.dart';
import '../../../testing/models/fake_tests.dart';

const _add = (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72);
const _multiply = (type: 'multiply', numbers: [34, 7], answer: 238);
const _divide = (type: 'divide', numbers: [84, 7], answer: 12);
const FakeQuestion _longest = (
  type: 'add_sub',
  numbers: [45.5, -12.25, 38, 27, -19, 64, -33, 21],
  answer: 131.25,
);

void main() {
  late FakeServices services;
  late FakeStudent anu;

  setUp(() {
    services = FakeServices();
    anu = services.api.students.first;
  });

  FakePaper givePaper(List<FakeQuestion> questions, {int level = 2}) {
    anu.toTake = [fakeToTake(9, 'Weekly 15', questions: questions.length)];
    return anu.papers[9] = FakePaper('Weekly 15', questions, level: level);
  }

  Future<void> start(WidgetTester tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await startTest(tester, 9);
  }

  testWidgets('the rules first, then sum by sum to the marks', (tester) async {
    final paper = givePaper([_add, _multiply, _divide]);
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tapVisible(tester, const Key('open-test-9'));
    expect(find.text('How it works'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('sums'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(paper.starts, 0); // reading the rules costs no time

    await tester.tap(find.byKey(const Key('start-test')));
    await settle(tester);
    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);
    for (final row in ['45', '12', '−8', '23']) {
      expect(find.text(row), findsOneWidget);
    }
    expect(find.byKey(const Key('key-.')), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('9:57'), findsOneWidget);

    await answerSum(tester, '72');
    expect(paper.answers, {1: 72}); // saved at once
    expect(find.text('34 × 7'), findsOneWidget);
    expect(find.text('Your answer'), findsOneWidget);
    await answerSum(tester, '200');
    expect(find.text('84 ÷ 7'), findsOneWidget);
    await answerSum(tester, '12');
    expect(find.text('You reached the last sum'), findsOneWidget);
    expect(find.text('All 3 answered'), findsOneWidget);

    anu.finished = [fakeFinished(9, 'Weekly 15', score: 2)];
    await press(tester, 'hand-in');
    await tester.pumpAndSettle();
    expect(find.text('You finished, Anu!'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('66.6% right · took 8 min 48 sec'), findsOneWidget);
    Finder count(String words, String n) =>
        find.descendant(of: find.byKey(Key('count-$words')), matching: find.text(n));
    expect(count('right', '2'), findsOneWidget);
    expect(count('wrong', '1'), findsOneWidget);
    expect(count('skipped', '0'), findsOneWidget);
    expect(find.textContaining('Rank'), findsNothing);

    // Home already knows.
    await tester.tap(find.byKey(const Key('marks-done')));
    await tester.pumpAndSettle();
    expect(find.text('No tests right now'), findsOneWidget);
    expect(find.text('Last result'), findsOneWidget);
  });

  testWidgets('Skip a sum, go back to it, and return to the same place', (tester) async {
    final paper = givePaper([_add, _multiply, _divide]);
    await start(tester);
    expect(find.byKey(const Key('skipped')), findsNothing);
    await press(tester, 'skip');
    expect(paper.skipped, {1}); // saved on the server
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.text('Skipped (1)'), findsOneWidget);

    // Half an answer, then back to sum 1.
    await press(tester, 'key-2');
    await press(tester, 'skipped');
    expect(find.text('Skipped sums'), findsOneWidget);
    expect(find.text('Back to sum 2'), findsOneWidget);
    await press(tester, 'skipped-1');
    expect(find.text('1 of 3'), findsOneWidget);
    await press(tester, 'key-7');
    await press(tester, 'key-2');
    expect(find.text('Save & go back'), findsOneWidget);
    await press(tester, 'save-next');
    expect(paper.answers, {1: 72});

    // On sum 2 again, with what was typed. Nothing is Skipped any more.
    expect(find.text('2 of 3'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('answer')), matching: find.text('2')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('skipped')), findsNothing);
  });

  testWidgets('back closes the Skipped panel, not the test', (tester) async {
    givePaper([_add, _multiply]);
    await start(tester);
    await press(tester, 'skip');
    await press(tester, 'skipped');
    await pressBack(tester);
    expect(find.text('Skipped sums'), findsNothing);
    expect(find.text('2 of 2'), findsOneWidget);

    // Looking at a Skipped sum without an answer is fine too.
    await press(tester, 'skipped');
    await press(tester, 'skipped-1');
    await press(tester, 'leave-skipped');
    expect(find.text('2 of 2'), findsOneWidget);
  });

  testWidgets('the last page: answer a Skipped sum or hand in without it', (tester) async {
    final paper = givePaper([_add, _multiply, _divide]);
    await start(tester);
    await press(tester, 'skip');
    await answerSum(tester, '238');
    await press(tester, 'skip');
    expect(find.text('1 answered · 2 skipped'), findsOneWidget);
    await press(tester, 'skipped-3');
    await answerSum(tester, '12');
    expect(find.text('2 answered · 1 skipped'), findsOneWidget);
    expect(find.byKey(const Key('skipped-3')), findsNothing); // answered ones stay closed
    await press(tester, 'hand-in');
    expect(find.text('Submit with 1 sum skipped?'), findsOneWidget);
    expect(paper.handedIn, isFalse);
    await press(tester, 'hand-in-yes');
    await tester.pumpAndSettle();
    expect(paper.handedIn, isTrue);
    expect(find.text('2/3'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('count-skipped')), matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('a double tap never hands in or Skips on the next page', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    await press(tester, 'skip');
    await answerSum(tester, '238');
    await press(tester, 'skipped-1');
    // Go back sits where Hand in comes.
    final button = tester.getCenter(find.byKey(const Key('leave-skipped')));
    await tester.pump(afterDoubleTap);
    await tester.tapAt(button);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('hand-in')), findsOneWidget);
    await tester.tapAt(button);
    await settle(tester);
    expect(paper.handedIn, isFalse);

    // Nor on the panel, whose Submit lies over the page's.
    await press(tester, 'hand-in');
    await tester.tap(find.byKey(const Key('hand-in-yes')));
    await settle(tester);
    expect(paper.handedIn, isFalse);
    await press(tester, 'hand-in-yes');
    expect(paper.handedIn, isTrue);
  });

  testWidgets('Submit with Skipped sums asks, and Go back keeps the test', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    await press(tester, 'skip');
    await press(tester, 'skip');
    expect(find.text('You skipped 2 sums'), findsOneWidget);
    expect(find.text('You reached the last sum'), findsNothing);
    expect(find.byIcon(Icons.check), findsNothing);
    await press(tester, 'hand-in');
    expect(find.text('Submit with 2 sums skipped?'), findsOneWidget);
    await press(tester, 'hand-in-no');
    expect(find.byKey(const Key('hand-in-yes')), findsNothing);

    // The phone's back button only closes the panel.
    await press(tester, 'hand-in');
    await pressBack(tester);
    expect(find.byKey(const Key('hand-in-yes')), findsNothing);
    expect(find.text('Leave the test?'), findsNothing);
    expect(paper.handedIn, isFalse);

    // The time runs out while it asks.
    await press(tester, 'hand-in');
    paper.runOut();
    await tester.pump(const Duration(seconds: 600));
    await settle(tester);
    expect(find.text("Time's up"), findsOneWidget);
    expect(find.byKey(const Key('hand-in-yes')), findsNothing);
  });

  testWidgets('the cross asks before it leaves, on a sum and on the last page', (tester) async {
    givePaper([_add]);
    await start(tester);
    for (final next in ['skip', 'hand-in']) {
      await press(tester, 'leave-test');
      expect(find.text('Leave the test?'), findsOneWidget);
      await press(tester, 'stay');
      await press(tester, next);
    }
  });

  testWidgets('after a restart the same sums are Skipped', (tester) async {
    givePaper([_add, _multiply, _divide]);
    await start(tester);
    await press(tester, 'skip');
    await answerSum(tester, '238');
    await reopenStudentApp(tester, services);
    await continueTest(tester, 9);
    expect(find.text('3 of 3'), findsOneWidget);
    expect(find.text('Skipped (1)'), findsOneWidget);
  });

  testWidgets('12 Skipped sums fit a small phone, in the panel and at the end', (tester) async {
    useSmallPhone(tester);
    givePaper([for (var i = 0; i < 13; i++) _add]);
    await start(tester);
    for (var i = 0; i < 12; i++) {
      await press(tester, 'skip');
    }
    await press(tester, 'skipped');
    await tester.ensureVisible(find.byKey(const Key('skipped-12')));
    await settle(tester);
    await press(tester, 'close-skipped');
    await answerSum(tester, '72');
    await tester.ensureVisible(find.byKey(const Key('skipped-12')));
    await settle(tester);
    await press(tester, 'skipped-12');
    expect(find.text('12 of 13'), findsOneWidget);
  });

  testWidgets('a Skipped number shows above Submit on a small phone', (tester) async {
    useSmallPhone(tester);
    givePaper([_add, _multiply]);
    await start(tester);
    await answerSum(tester, '72');
    await press(tester, 'skip');
    // Without scrolling.
    final number = tester.getRect(find.byKey(const Key('skipped-2')));
    expect(number.bottom, lessThan(tester.getRect(find.byKey(const Key('hand-in'))).top));
  });

  testWidgets('leaving asks first, and Continue goes on where it was', (tester) async {
    final paper = givePaper([_add, _multiply, _divide]);
    await start(tester);
    await answerSum(tester, '72');
    await press(tester, 'skip');

    await pressBack(tester);
    expect(find.text('Leave the test?'), findsOneWidget);
    expect(find.textContaining('The timer keeps running.'), findsOneWidget);
    await press(tester, 'stay');
    expect(find.text('Leave the test?'), findsNothing);
    expect(find.text('3 of 3'), findsOneWidget);

    paper.secondsLeft = 432;
    await leaveTest(tester);
    expect(find.text('You stopped at sum 3 of 3. Your answers are saved.'), findsOneWidget);
    expect(find.text('7:12 left'), findsOneWidget);

    paper.secondsLeft = 400;
    await continueTest(tester, 9);
    expect(find.text('How it works'), findsNothing);
    expect(find.text('3 of 3'), findsOneWidget);
    expect(find.text('Skipped (1)'), findsOneWidget);
    expect(find.text('6:40'), findsOneWidget); // the server's time
  });

  testWidgets('the app closed in a test: Home says Continue before the server answers', (
    tester,
  ) async {
    givePaper([_add, _multiply]);
    await start(tester);
    final held = services.api.on(Call.tests).held = Completer<void>();
    await reopenStudentApp(tester, services);
    expect(find.text('Continue test'), findsOneWidget);
    expect(find.text('Start test'), findsNothing);
    held.complete();
    await settle(tester);
  });

  testWidgets('Continue without internet can be tried again', (tester) async {
    givePaper([_add, _multiply]);
    await start(tester);
    await reopenStudentApp(tester, services);
    services.api.offline = true;
    await continueTest(tester, 9);
    expect(find.text('1 of 2'), findsNothing);
    services.api.offline = false;
    await press(tester, 'continue');
    expect(find.text('1 of 2'), findsOneWidget);
  });

  testWidgets('Continue after the time ran out shows the marks', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    await answerSum(tester, '72');
    await reopenStudentApp(tester, services);
    paper.runOut();
    await continueTest(tester, 9);
    expect(find.text('1/2'), findsOneWidget);
  });

  testWidgets('back from another app: the time comes from the server again', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    await tester.tap(find.byKey(const Key('key-7')));
    paper.secondsLeft = 300;
    sleepAndWake(tester);
    await settle(tester);
    expect(find.text('5:00'), findsOneWidget);
    // What was typed is still there.
    expect(
      find.descendant(of: find.byKey(const Key('answer')), matching: find.text('7')),
      findsOneWidget,
    );
  });

  testWidgets("time runs out: handed in, Time's up, then the marks", (tester) async {
    final paper = givePaper([_add, _multiply])..secondsLeft = 5;
    await start(tester);
    await answerSum(tester, '72');
    paper.runOut();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(paper.handedIn, isTrue);
    expect(find.text("Time's up"), findsOneWidget);
    await tester.tap(find.byKey(const Key('see-marks')));
    await tester.pumpAndSettle();
    expect(find.text('1/2'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('count-skipped')), matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('an answer still on its way when time runs out counts', (tester) async {
    final paper = givePaper([_add, _multiply])..secondsLeft = 5;
    await start(tester);
    final held = services.api.on(Call.answer).held = Completer<void>();
    await answerSum(tester, '72');
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.text('Submitting your answers.'), findsOneWidget);
    expect(paper.handedIn, isFalse);
    held.complete();
    await tester.pumpAndSettle();
    expect(paper.answers, {1: 72});
    expect(paper.handedIn, isTrue);
    expect(find.text('Your answers were submitted for you.'), findsOneWidget);
  });

  testWidgets('no internet when time runs out: See my marks tries again', (tester) async {
    final paper = givePaper([_add, _multiply])..secondsLeft = 5;
    await start(tester);
    services.api.offline = true;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your answers are saved on this phone.'), findsOneWidget);
    services.api.offline = false;
    paper.runOut();
    await tester.tap(find.byKey(const Key('see-marks')));
    await tester.pumpAndSettle();
    expect(find.text('0/2'), findsOneWidget);
  });

  testWidgets('back online after 11 minutes: it says the answers came too late', (tester) async {
    final paper = givePaper([_add, _multiply])..secondsLeft = 5;
    await start(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    services.api.offline = false;
    paper.runOut(minutesLate: 11);
    await tester.tap(find.byKey(const Key('see-marks')));
    await tester.pumpAndSettle();
    expect(find.text('0/2'), findsOneWidget);
    expect(
      find.text('1 answer arrived after the test was submitted, so it gets no marks.'),
      findsOneWidget,
    );
  });

  testWidgets('the server handed it in first: Time is up, not an error', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    paper.runOut(minutesLate: 11);
    await answerSum(tester, '72');
    await tester.pumpAndSettle();
    expect(find.text("Time's up"), findsOneWidget);
  });

  testWidgets('no internet: keep answering, and all is sent in order later', (tester) async {
    final paper = givePaper([_add, _multiply, _divide]);
    await start(tester);
    services.api.offline = true;
    await tester.pump(const Duration(seconds: 10));
    await answerSum(tester, '72');
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.textContaining('No internet. Keep going'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await press(tester, 'skip');
    await answerSum(tester, '12');
    expect(find.text('2 answered · 1 skipped'), findsOneWidget);
    expect(paper.arrived, isEmpty);

    services.api.offline = false;
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
    expect([for (final (question, _) in paper.arrived) question], [1, 2, 3]);
    expect(paper.arrived.first.$2, 590); // when it was given, not when it arrived
    expect(paper.answers, {1: 72, 3: 12});
    expect(find.textContaining('No internet'), findsNothing);
  });

  testWidgets('unsent answers survive closing the app', (tester) async {
    final paper = givePaper([_add, _multiply, _divide]);
    await start(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    await press(tester, 'skip');
    await reopenStudentApp(tester, services);
    expect(find.textContaining('Your answers are saved on this phone.'), findsOneWidget);
    expect(paper.arrived, isEmpty);

    services.api.offline = false;
    await reopenStudentApp(tester, services);
    expect(paper.answers, {1: 72});
    expect(paper.skipped, {2});
    await continueTest(tester, 9);
    expect(find.text('3 of 3'), findsOneWidget);
  });

  testWidgets("another child's login never sends them", (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    await leaveTest(tester);
    await logOut(tester);
    services.api.offline = false;
    final other = services.api.students[1];
    await logIn(tester, other.rollNumber, other.password);
    await tester.pump(const Duration(seconds: 11));
    expect(paper.arrived, isEmpty);

    await logOut(tester);
    await logInAsAnu(tester);
    expect(paper.answers, {1: 72});
  });

  testWidgets('handing in without internet: sent later, then the marks', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    await answerSum(tester, '238');
    await press(tester, 'hand-in');
    expect(find.text('Your answers are not sent yet'), findsOneWidget);
    expect(paper.handedIn, isFalse);

    services.api.offline = false;
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(paper.answers, {1: 72, 2: 238}); // before the hand-in
    expect(paper.handedInAt, greaterThan(590)); // when it was pressed
    expect(find.text('2/2'), findsOneWidget);
  });

  testWidgets('a hand-in that waits shows on Home, without Continue', (tester) async {
    final paper = givePaper([_add]);
    await start(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    await press(tester, 'hand-in');
    await tester.tap(find.byKey(const Key('waiting-done')));
    await tester.pumpAndSettle();
    expect(find.text('Not sent yet'), findsOneWidget);
    expect(find.byKey(const Key('continue-test-9')), findsNothing);

    services.api.offline = false;
    await reopenStudentApp(tester, services);
    expect(paper.answers, {1: 72});
    expect(paper.handedIn, isTrue);
  });

  testWidgets('handed in already when an answer arrives: the marks show', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    paper.handedIn = true;
    await answerSum(tester, '72');
    await tester.pumpAndSettle();
    expect(find.text('0/2'), findsOneWidget);
  });

  testWidgets('answered on another phone: that answer stays', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    paper.answers[1] = 70;
    await answerSum(tester, '72');
    expect(paper.answers[1], 70);
    expect(find.text('2 of 2'), findsOneWidget);
  });

  /// The family opens the test on their other phone.
  void openOnOtherPhone(FakePaper paper) => paper.phoneKey = 'other phone';

  void wakeUp(WidgetTester tester) {
    sleepAndWake(tester);
  }

  const movedTitle = 'This test was opened on another phone';

  testWidgets('opened on a second phone: the answers so far and the time left', (tester) async {
    final paper = givePaper([_add, _multiply, _divide])
      ..starts = 1
      ..secondsLeft = 380
      ..answers[1] = 72;
    openOnOtherPhone(paper);
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await continueTest(tester, 9);
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.text('6:20'), findsOneWidget);
    await answerSum(tester, '238');
    expect(paper.answers, {1: 72, 2: 238});
  });

  testWidgets('moved to another phone: the lost answer is told and can be given again', (
    tester,
  ) async {
    final paper = givePaper([_add, _multiply, _divide]);
    await start(tester);
    await answerSum(tester, '72');
    openOnOtherPhone(paper);
    await answerSum(tester, '238');
    expect(find.text(movedTitle), findsOneWidget);
    expect(find.textContaining('are lost'), findsOneWidget);
    expect(paper.answers, {1: 72});

    // It moves back.
    await press(tester, 'continue-here');
    expect(find.text('2 of 3'), findsOneWidget);
    await answerSum(tester, '238');
    expect(paper.answers, {1: 72, 2: 238});
    expect(find.text('3 of 3'), findsOneWidget);
  });

  testWidgets('waking up does not take the test back, and nothing is lost', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    openOnOtherPhone(paper);
    wakeUp(tester);
    await settle(tester);
    expect(find.text(movedTitle), findsOneWidget);
    expect(find.textContaining('are lost'), findsNothing);
    expect(paper.phoneKey, 'other phone');
  });

  testWidgets('Hand in on the first phone does not hand in', (tester) async {
    final paper = givePaper([_add]);
    await start(tester);
    await answerSum(tester, '72');
    openOnOtherPhone(paper);
    await press(tester, 'hand-in');
    expect(find.text(movedTitle), findsOneWidget);
    expect(paper.handedIn, isFalse);
  });

  testWidgets('moved while it waited to hand in: not the marks, the answers are lost', (
    tester,
  ) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    await answerSum(tester, '238');
    await press(tester, 'hand-in');
    openOnOtherPhone(paper);
    paper.handedIn = true;
    services.api.offline = false;
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
    expect(find.text(movedTitle), findsOneWidget);
    expect(find.textContaining('are lost'), findsOneWidget);
    expect(paper.answers, isEmpty);

    // Handed in on the other phone meanwhile: its marks.
    await press(tester, 'continue-here');
    await tester.pumpAndSettle();
    expect(find.text('0/2'), findsOneWidget);
  });

  testWidgets('the first phone comes back on: Home says the answers are lost', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    openOnOtherPhone(paper);
    services.api.offline = false;
    await reopenStudentApp(tester, services);
    const lost =
        "Weekly 15 was opened on another phone. Answers not sent from this phone are lost.";
    expect(find.text(lost), findsOneWidget);
    expect(paper.phoneKey, 'other phone');

    await continueTest(tester, 9);
    expect(find.text(movedTitle), findsOneWidget);
    await press(tester, 'continue-here');
    expect(find.text('1 of 2'), findsOneWidget);
    await leaveTest(tester);
    expect(find.text(lost), findsNothing);
  });

  testWidgets('an answer that cannot be sent never takes the test back unseen', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    services.api.on(Call.answer).fault = Fault.offline;
    services.api.on(Call.handIn).fault = Fault.offline;
    await answerSum(tester, '72');
    await leaveTest(tester);
    openOnOtherPhone(paper);
    await continueTest(tester, 9);
    expect(find.text(movedTitle), findsOneWidget);
    expect(find.textContaining('are lost'), findsOneWidget);
    expect(paper.phoneKey, 'other phone');
  });

  testWidgets('an old Hand in does not hand in after the test moved back', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    await press(tester, 'skip');
    await press(tester, 'skip');
    final slow = services.api.on(Call.handIn)
      ..held = Completer<void>()
      ..fault = Fault.offline;
    await press(tester, 'hand-in');
    await press(tester, 'hand-in-yes');
    openOnOtherPhone(paper);
    wakeUp(tester);
    await settle(tester);
    await press(tester, 'continue-here');
    slow.held!.complete();
    await settle(tester);
    slow.fault = null;
    await tester.pump(const Duration(seconds: 11));
    await settle(tester);
    expect(paper.handedIn, isFalse);
  });

  testWidgets('a double tap on Continue here does not hand in', (tester) async {
    final paper = givePaper([_add]);
    await start(tester);
    await answerSum(tester, '72');
    openOnOtherPhone(paper);
    wakeUp(tester);
    await settle(tester);
    await press(tester, 'continue-here');
    await tester.tap(find.byKey(const Key('hand-in')));
    await settle(tester);
    expect(paper.handedIn, isFalse);
    await press(tester, 'hand-in');
    expect(paper.handedIn, isTrue);
  });

  testWidgets('the same phone after a restart still holds the test', (tester) async {
    final paper = givePaper([_add, _multiply]);
    await start(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    services.api.offline = false;
    await reopenStudentApp(tester, services);
    expect(paper.answers, {1: 72});
  });

  testWidgets('Level 8: the point key, and the longest sum fits a small phone', (tester) async {
    useSmallPhone(tester);
    final paper = givePaper([_longest], level: 8);
    await start(tester);
    expect(find.text('−12.25'), findsOneWidget);
    expect(find.text('38.00'), findsOneWidget); // the points line up
    // Eight rows, still big enough to read.
    expect(tester.getSize(find.byKey(const Key('sum'))).height, greaterThan(8 * 16));
    await press(tester, 'key-7');
    final answer = find.byKey(const Key('answer'));
    final typed = tester.getRect(find.descendant(of: answer, matching: find.text('7')));
    expect(typed.bottom, lessThanOrEqualTo(tester.getRect(answer).bottom - 2)); // the edge
    await press(tester, 'key-backspace');
    await answerSum(tester, '131.25');
    expect(paper.answers, {1: 131.25});
  });

  testWidgets('no internet on a small phone: the longest sum still fits', (tester) async {
    useSmallPhone(tester);
    givePaper([_add, _longest], level: 8);
    await start(tester);
    services.api.offline = true;
    await answerSum(tester, '72');
    expect(find.text('No internet. Keep going.'), findsOneWidget);
    expect(tester.getSize(find.byKey(const Key('key-5'))).height, 44);
    // Eight rows, still big enough to read.
    expect(tester.getSize(find.byKey(const Key('sum'))).height, greaterThan(8 * 14));
  });

  testWidgets('Login paused in the middle: the test goes on to its marks', (tester) async {
    givePaper([_add, _multiply]);
    anu
      ..toTake = [...anu.toTake, fakeToTake(10, 'Weekly 16')]
      ..papers[10] = FakePaper('Weekly 16', [_divide]);
    await start(tester);
    anu.loginPaused = true;
    await answerSum(tester, '72');
    sleepAndWake(tester);
    await settle(tester);
    await answerSum(tester, '238');
    await press(tester, 'hand-in');
    await tester.pumpAndSettle();
    expect(find.text('2/2'), findsOneWidget);

    // Another test can't start, and the page says why.
    await tapVisible(tester, const Key('marks-done'));
    await startTest(tester, 10);
    expect(
      find.text(
        "Your academy's login is stopped for now. You can only finish the test you started.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('an ended login closes the test', (tester) async {
    givePaper([_add]);
    await start(tester);
    anu.archived = true;
    sleepAndWake(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-submit')), findsOneWidget);
  });

  testWidgets('handed in while the list could not load again: Home does not offer Start', (
    tester,
  ) async {
    givePaper([_add]);
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.api.on(Call.tests).fault = Fault.offline;
    await startTest(tester, 9);
    services.api.offline = true;
    await answerSum(tester, '72');
    await press(tester, 'hand-in');
    await tapVisible(tester, const Key('waiting-done'));
    expect(find.text('Not sent yet'), findsOneWidget);
    expect(find.byKey(const Key('open-test-9')), findsNothing);
  });

  testWidgets('a button that is busy still has its name for a screen reader', (tester) async {
    givePaper([_add]);
    await start(tester);
    final held = services.api.on(Call.handIn).held = Completer<void>();
    await press(tester, 'skip');
    await press(tester, 'hand-in');
    await press(tester, 'hand-in-yes');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const Key('hand-in'))),
      isSemantics(label: 'Submit', isButton: true, isEnabled: false),
    );
    held.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('a screen reader hears that a panel opened, and its time in words', (tester) async {
    givePaper([_add, _multiply]).secondsLeft = 61;
    await start(tester);
    await press(tester, 'skip');
    await press(tester, 'skipped');
    expect(
      tester.getSemantics(find.text('Skipped sums')),
      isSemantics(label: 'Skipped sums', isLiveRegion: true),
    );
    expect(find.bySemanticsLabel(RegExp(r'^1 minute.* left$')), findsWidgets);
    await press(tester, 'close-skipped');
    await pressBack(tester);
    expect(
      tester.getSemantics(find.text('Leave the test?')),
      isSemantics(label: 'Leave the test?', isLiveRegion: true),
    );
    await pressBack(tester);
    expect(find.text('Leave the test?'), findsNothing);
    expect(find.text('2 of 2'), findsOneWidget);
  });
}
