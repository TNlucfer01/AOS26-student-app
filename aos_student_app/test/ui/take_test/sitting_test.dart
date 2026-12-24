// AOS26: which sum comes next, without a server, a timer or a screen.

import 'package:aos_student_app/domain/models/handed_in.dart';
import 'package:aos_student_app/domain/models/running_test.dart';
import 'package:aos_student_app/ui/take_test/view_models/sitting.dart';
import 'package:flutter_test/flutter_test.dart';

RunningTest _paper({Set<int> answered = const {}}) => RunningTest(
  level: 2,
  secondsLeft: 600,
  questions: [
    for (var id = 11; id <= 13; id++)
      Question(
        id: id,
        type: QuestionType.addSub,
        numbers: const [1, 2],
        answered: answered.contains(id),
        skipped: false,
      ),
  ],
);

void main() {
  test('a Skipped sum is opened again, then back to where the student was', () {
    final sitting = Sitting(lateAnswersCount: true)..open(_paper());
    sitting.saved(11, skipped: true);
    expect(sitting.questionNumber, 2);
    sitting.type(sitting.typed.press('5'));
    sitting.openSkipped(1);
    expect((sitting.questionNumber, sitting.returnNumber), (1, 2));
    sitting.saved(11, skipped: false);
    expect(sitting.skippedNumbers, isEmpty);
    expect((sitting.questionNumber, sitting.typed.text), (2, '5'));
  });

  test('after the last sum comes the last page', () {
    final sitting = Sitting(lateAnswersCount: true)..open(_paper(answered: {11, 12}));
    expect(sitting.questionNumber, 3);
    sitting.saved(13, skipped: true);
    expect(sitting.step, TakeTestStep.last);
    expect(sitting.answeredCount, 2);
    expect(sitting.skippedNumbers, [3]);
  });

  test('coming back to the app stays on the open Skipped sum', () {
    final sitting = Sitting(lateAnswersCount: true)..open(_paper());
    sitting
      ..saved(11, skipped: true)
      ..openSkipped(1)
      ..open(_paper());
    expect((sitting.questionNumber, sitting.goingBack), (1, true));
  });

  test('an answer kept after the page changed goes to its own sum', () {
    final sitting = Sitting(lateAnswersCount: true)..open(_paper());
    sitting
      ..open(_paper(answered: {11}))
      ..saved(11, skipped: false);
    expect((sitting.answeredCount, sitting.questionNumber), (1, 2));
  });

  group('the end', () {
    const inTime = HandedIn(timeUp: false, marks: null);
    const byTheClock = HandedIn(timeUp: true, marks: null);
    Sitting atTheEnd({bool late = true}) =>
        Sitting(lateAnswersCount: late)..open(_paper(answered: {11, 12, 13}));

    test('handed in: the marks, and the time running out changes nothing', () {
      final sitting = atTheEnd()
        ..handInSent()
        ..handInArrived(inTime);
      expect(sitting.timeRanOut(), isFalse);
      expect((sitting.step, sitting.handIn), (TakeTestStep.marks, HandInState.done));
    });

    test('it waits: a test goes on waiting when the time is up, an exam is over', () {
      for (final (late, step) in [(true, TakeTestStep.waiting), (false, TakeTestStep.timeUp)]) {
        final sitting = atTheEnd(late: late)
          ..handInSent()
          ..handInWaits();
        expect(sitting.timeRanOut(), isFalse, reason: 'it is on its way already');
        expect((sitting.step, sitting.handIn), (step, HandInState.waits));
      }
    });

    test("time up: Time's up stays until the student asks for the marks", () {
      final sitting = atTheEnd();
      expect(sitting.timeRanOut(), isTrue);
      sitting.seeMarks();
      expect(sitting.step, TakeTestStep.timeUp, reason: 'no marks yet');
      sitting
        ..handInArrived(byTheClock)
        ..handInWaits() // an older answer changes nothing
        ..handInRefused();
      expect((sitting.step, sitting.handIn), (TakeTestStep.timeUp, HandInState.done));
      sitting.seeMarks();
      expect(sitting.step, TakeTestStep.marks);
    });

    test("the server's clock was first: Time's up", () {
      final sitting = atTheEnd()..handInArrived(byTheClock);
      expect(sitting.step, TakeTestStep.timeUp);
    });

    test('refused after a wait: back to Hand in', () {
      final sitting = atTheEnd()
        ..handInWaits()
        ..handInRefused();
      expect((sitting.step, sitting.handIn), (TakeTestStep.last, HandInState.refused));
    });

    test('a paper that comes too late does not open it again', () {
      expect(atTheEnd().canOpen, isTrue);
      expect(Sitting.moved(lateAnswersCount: true).canOpen, isTrue);
      expect((atTheEnd()..timeRanOut()).canOpen, isFalse);
      expect((atTheEnd()..handInWaits()).canOpen, isFalse);
      expect((atTheEnd()..handInArrived(inTime)).canOpen, isFalse);
    });
  });
}
