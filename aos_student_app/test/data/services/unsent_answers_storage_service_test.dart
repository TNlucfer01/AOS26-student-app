// AOS26: the answers kept on the phone (ticket #10).

import 'package:aos_student_app/data/services/unsent_answers_storage_service.dart';
import 'package:aos_student_app/domain/models/running_test.dart';
import 'package:aos_student_app/domain/models/unsent_answer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/services/fake_text_store.dart';

void main() {
  test('gives back what was kept, in order: an answer, a Skip, a hand-in', () async {
    final storage = UnsentAnswersStorageService(FakeTextStore());
    final kept = [
      const UnsentAnswer(
        sitting: (studentId: 1, paperId: 9),
        questionId: 4,
        answer: 12.5,
        timeTakenMs: 800,
        secondsLeft: 90,
      ),
      const UnsentAnswer(
        sitting: (studentId: 1, paperId: 9),
        questionId: 5,
        answer: null,
        timeTakenMs: 300,
        secondsLeft: 80,
      ),
      const UnsentAnswer.handIn(sitting: (studentId: 1, paperId: 9), secondsLeft: 70),
    ];
    await storage.write(SittingKind.test, kept);
    final read = await storage.read(SittingKind.test);
    expect([for (final a in read) a.toJson()], [for (final a in kept) a.toJson()]);
    expect([for (final a in read) a.isHandIn], [false, false, true]);
    // An exam can have the same id as a test.
    expect(await storage.read(SittingKind.exam), isEmpty);
  });

  test('one it cannot read does not take the others with it', () async {
    final store = FakeTextStore();
    final storage = UnsentAnswersStorageService(store);
    const good = UnsentAnswer(
      sitting: (studentId: 1, paperId: 9),
      questionId: 4,
      answer: 12.5,
      timeTakenMs: 800,
      secondsLeft: 90,
    );
    await storage.write(SittingKind.test, [good]);
    final name = UnsentAnswersStorageService.nameOf(SittingKind.test);
    store.texts[name] = store.texts[name]!.replaceFirst('[', '[{"odd": 1}, ');
    final read = await storage.read(SittingKind.test);
    expect([for (final a in read) a.toJson()], [good.toJson()]);
  });

  test('text it cannot read is no answers, not a crash', () async {
    final storage = UnsentAnswersStorageService(
      FakeTextStore()..texts[UnsentAnswersStorageService.nameOf(SittingKind.test)] = 'not json',
    );
    expect(await storage.read(SittingKind.test), isEmpty);
  });
}
