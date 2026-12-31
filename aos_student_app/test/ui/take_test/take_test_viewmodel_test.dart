// AOS26: the test's timer on a phone that slept (ticket #10).

import 'package:aos_student_app/ui/take_test/view_models/sitting.dart';
import 'package:aos_student_app/ui/take_test/view_models/take_test_viewmodel.dart';
import 'package:aos_student_app/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/app.dart';
import '../../../testing/fakes/services/fake_api_client.dart';
import '../../../testing/models/fake_tests.dart';
import '../../../testing/repositories.dart';

void main() {
  late FakeApiClient api;
  late FakePaper paper;
  late TakeTestViewModel viewModel;
  late DateTime now;

  setUp(() async {
    final services = FakeServices();
    api = services.api;
    final anu = api.students.first;
    anu.toTake = [fakeToTake(9, 'Weekly 15')];
    const add = (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72);
    paper = anu.papers[9] = FakePaper('Weekly 15', [add, add], secondsLeft: 300);
    final all = fakeRepositories(services);
    addTearDown(all.dispose);
    await all.auth.login(rollNumber: anu.rollNumber, password: anu.password);
    await all.tests.list.load();
    now = DateTime(2026, 12, 23, 17);
    phoneNow = () => now;
    addTearDown(() => phoneNow = DateTime.now);
    viewModel = TakeTestViewModel(testsRepository: all.tests, testId: 9);
    addTearDown(viewModel.dispose);
    await viewModel.start.execute();
    api.offline = true;
  });

  Future<void> answer() async {
    viewModel
      ..press('7')
      ..press('2');
    await viewModel.save.execute();
  }

  test('time runs out while the phone sleeps offline: a new answer never counts', () async {
    now = now.add(const Duration(minutes: 6));
    await answer();
    expect(viewModel.step, TakeTestStep.timeUp);
    api.offline = false;
    await viewModel.seeMarks.execute();
    expect(paper.arrived, isEmpty);
  });

  test('a shorter sleep takes its time off the timer', () async {
    now = now.add(const Duration(minutes: 2));
    await answer();
    expect(viewModel.secondsLeft, 180);
    expect(viewModel.sitting.answeredCount, 1);
  });

  test('a clock set ahead: the server says there is time left, so the test goes on', () async {
    api.offline = false;
    paper.secondsLeft = 290;
    now = now.add(const Duration(minutes: 15));
    await answer();
    await pumpEventQueue();
    expect(viewModel.step, TakeTestStep.question);
    expect(viewModel.secondsLeft, greaterThan(280));
    expect(paper.answers, {1: 72});
    expect(paper.handedIn, isFalse);
  });

  test('woken up after the time: the server agrees, and it is handed in', () async {
    api.offline = false;
    paper.runOut();
    now = now.add(const Duration(minutes: 6));
    await answer();
    expect(viewModel.step, TakeTestStep.timeUp);
    expect(paper.arrived, isEmpty);
  });

  test('a clock set back gives no extra time', () async {
    now = now.subtract(const Duration(hours: 1));
    await answer();
    expect(viewModel.secondsLeft, 300);
  });
}
