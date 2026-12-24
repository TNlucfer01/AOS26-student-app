// AOS26: where the answers of a test are, without a list or a page.

import 'dart:async';

import 'package:aos_student_app/config/dependencies.dart';
import 'package:aos_student_app/data/repositories/auth/auth_repository.dart';
import 'package:aos_student_app/data/repositories/sittings/sitting_repository.dart';
import 'package:aos_student_app/domain/models/sitting_id.dart';
import 'package:aos_student_app/domain/models/sitting_status.dart';
import 'package:aos_student_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/app.dart';
import '../../../../testing/fakes/services/fake_api_client.dart';
import '../../../../testing/models/fake_tests.dart';
import '../../../../testing/repositories.dart';

void main() {
  late FakeApiClient api;
  late FakePaper paper;
  late Repositories all;
  late AuthRepository auth;
  late SittingRepository sittings;
  late SittingId id;

  setUp(() async {
    final services = FakeServices();
    api = services.api;
    final anu = api.students.first;
    const add = (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72);
    paper = anu.papers[9] = FakePaper('Weekly 15', [add, add]);
    all = fakeRepositories(services);
    addTearDown(all.dispose);
    auth = all.auth;
    await auth.login(rollNumber: anu.rollNumber, password: anu.password);
    sittings = all.tests.sittings;
    id = sittings.idOf(9);
  });

  Future<void> answer(int question) async {
    await sittings.saveAnswer(
      id,
      questionId: question,
      answer: 72,
      timeTakenMs: 1000,
      secondsLeft: 60,
    );
    await pumpEventQueue();
  }

  test('not read, sent, waiting, and a hand-in that waits', () async {
    expect(sittings.statusOf(id), isA<NotReadYet>());
    await sittings.start(id, takeOver: true);
    await answer(1);
    expect(sittings.statusOf(id), isA<AllSent>());
    api.offline = true;
    await answer(2);
    expect(
      sittings.statusOf(id),
      isA<AnswersWait>().having((s) => s.noInternet, 'noInternet', isTrue),
    );
    await sittings.handIn(id, secondsLeft: 50);
    expect(sittings.statusOf(id), isA<HandInWaits>());
    api.offline = false;
    await sittings.sendUnsent();
    expect(sittings.statusOf(id), isA<HandedInHere>());
    expect(paper.handedIn, isTrue);
  });

  test('handed in elsewhere', () async {
    await sittings.start(id, takeOver: true);
    paper.handedIn = true;
    await answer(1);
    expect(sittings.statusOf(id), isA<HandedInElsewhere>());
  });

  test('moved to another phone with an answer still here: it is lost', () async {
    await sittings.start(id, takeOver: true);
    paper.phoneKey = 'other phone';
    await answer(1);
    expect(
      sittings.statusOf(id),
      isA<OnOtherPhone>().having((s) => s.lostAnswers, 'lostAnswers', isTrue),
    );
  });

  test('the server is broken at Hand in: it is kept and sent later', () async {
    await sittings.start(id, takeOver: true);
    api.on(Call.handIn).fault = Fault.broken;
    expect(await sittings.handIn(id, secondsLeft: 50), isA<Ok<void>>());
    expect(sittings.statusOf(id), isA<HandInWaits>());
    api.on(Call.handIn).fault = null;
    await sittings.sendUnsent();
    expect(paper.handedIn, isTrue);
  });

  test('the server says no to Hand in: it says why, and a later one works', () async {
    expect(await sittings.handIn(id, secondsLeft: 50), isA<Failure<void>>());
    expect(sittings.statusOf(id), isA<AllSent>());
    await sittings.start(id, takeOver: true);
    expect(await sittings.handIn(id, secondsLeft: 50), isA<Ok<void>>());
    expect(sittings.statusOf(id), isA<HandedInHere>());
  });

  test("a slow Hand in never hands in the brother's exam", () async {
    final ravi = api.students.last;
    final anus = api.students.first.examPapers[7] = FakePaper('State Open', const []);
    final ravis = ravi.examPapers[7] = FakePaper('State Open', const []);
    final exams = all.competitions.sittings;
    final anusExam = exams.idOf(7);
    await exams.start(anusExam, takeOver: true);
    final slow = api.on(Call.handIn)
      ..held = Completer<void>()
      ..fault = Fault.offline;
    final handingIn = exams.handIn(anusExam, secondsLeft: 100);
    await pumpEventQueue();

    await auth.logout();
    await auth.login(rollNumber: ravi.rollNumber, password: ravi.password);
    await exams.start(exams.idOf(7), takeOver: true);
    slow.held!.complete();
    await handingIn;
    slow.fault = null;
    await exams.sendUnsent();
    await pumpEventQueue();
    expect(ravis.handedIn, isFalse);

    await auth.logout();
    await auth.login(rollNumber: 'AB10042', password: 'anu password');
    await exams.sendUnsent();
    expect(anus.handedIn, isTrue);
    expect(ravis.handedIn, isFalse);
  });

  test('Late answers count for 10 minutes', () async {
    await sittings.start(id, takeOver: true);
    api.offline = true;
    await answer(1);
    paper.runOut(minutesLate: 9);
    api.offline = false;
    await sittings.sendUnsent();
    expect(paper.answers, {1: 72});
    api.offline = true;
    await answer(2);
    paper.runOut(minutesLate: 11);
    api.offline = false;
    await sittings.sendUnsent();
    expect(paper.answers, {1: 72});
    expect(sittings.statusOf(id), isA<HandedInElsewhere>());
  });
}
