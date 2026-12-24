// AOS26: which sum comes next, without a server, a timer or a screen.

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
    final sitting = Sitting()..open(_paper());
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
    final sitting = Sitting()..open(_paper(answered: {11, 12}));
    expect(sitting.questionNumber, 3);
    sitting.saved(13, skipped: true);
    expect(sitting.step, TakeTestStep.last);
    expect(sitting.answeredCount, 2);
    expect(sitting.skippedNumbers, [3]);
  });

  test('coming back to the app stays on the open Skipped sum', () {
    final sitting = Sitting()..open(_paper());
    sitting
      ..saved(11, skipped: true)
      ..openSkipped(1)
      ..open(_paper());
    expect((sitting.questionNumber, sitting.goingBack), (1, true));
  });

  test('an answer kept after the page changed goes to its own sum', () {
    final sitting = Sitting()..open(_paper());
    sitting
      ..open(_paper(answered: {11}))
      ..saved(11, skipped: false);
    expect((sitting.answeredCount, sitting.questionNumber), (1, 2));
  });
}
