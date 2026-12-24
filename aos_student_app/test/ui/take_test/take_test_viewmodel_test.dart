// AOS26: the test's timer on a phone that slept (ticket #10).

import 'package:aos_student_app/data/repositories/auth/auth_repository.dart';
import 'package:aos_student_app/data/repositories/sittings/sitting_repository.dart';
import 'package:aos_student_app/data/repositories/sittings/sitting_server.dart';
import 'package:aos_student_app/data/repositories/tests/tests_repository.dart';
import 'package:aos_student_app/ui/take_test/view_models/sitting.dart';
import 'package:aos_student_app/ui/take_test/view_models/take_test_viewmodel.dart';
import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';
import 'package:aos_student_app/data/services/phone_key_storage_service.dart';
import 'package:aos_student_app/data/services/token_storage_service.dart';
import 'package:aos_student_app/data/services/unsent_answers_storage_service.dart';
import 'package:aos_student_app/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/fakes/services/fake_text_store.dart';
import '../../../testing/fakes/services/fake_api_client.dart';
import '../../../testing/fakes/services/fake_external_link_service.dart';
import '../../../testing/models/fake_tests.dart';

void main() {
  late FakeApiClient api;
  late FakePaper paper;
  late TakeTestViewModel viewModel;
  late DateTime now;

  setUp(() async {
    api = FakeApiClient();
    final anu = api.students.first;
    anu.toTake = [fakeToTake(9, 'Weekly 15')];
    const add = (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72);
    paper = anu.papers[9] = FakePaper('Weekly 15', [add, add], secondsLeft: 300);
    final store = FakeTextStore();
    final lastLoaded = LastLoadedStorageService(store);
    final auth = AuthRepository(
      apiClient: api,
      tokenStorage: TokenStorageService(store),
      lastLoaded: lastLoaded,
      links: FakeExternalLinkService(),
    );
    addTearDown(auth.dispose);
    await auth.login(rollNumber: anu.rollNumber, password: anu.password);
    final repository = TestsRepository(
      apiClient: api,
      lastLoaded: lastLoaded,
      auth: auth,
      sittings: SittingRepository(
        apiClient: api,
        server: TestsOnServer(api),
        unsentAnswers: UnsentAnswersStorageService(store),
        phoneKey: PhoneKeyStorageService(store),
        auth: auth,
      ),
    );
    addTearDown(repository.dispose);
    await repository.load();
    now = DateTime(2026, 12, 23, 17);
    phoneNow = () => now;
    addTearDown(() => phoneNow = DateTime.now);
    viewModel = TakeTestViewModel(testsRepository: repository, testId: 9);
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

  test('a clock set back gives no extra time', () async {
    now = now.subtract(const Duration(hours: 1));
    await answer();
    expect(viewModel.secondsLeft, 300);
  });
}
