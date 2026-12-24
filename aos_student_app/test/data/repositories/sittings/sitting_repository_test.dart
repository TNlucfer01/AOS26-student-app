// AOS26: where the answers of a test are, without a list or a page.

import 'package:aos_student_app/data/repositories/auth/auth_repository.dart';
import 'package:aos_student_app/data/repositories/sittings/sitting_repository.dart';
import 'package:aos_student_app/data/repositories/sittings/sitting_server.dart';
import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';
import 'package:aos_student_app/data/services/phone_key_storage_service.dart';
import 'package:aos_student_app/data/services/token_storage_service.dart';
import 'package:aos_student_app/data/services/unsent_answers_storage_service.dart';
import 'package:aos_student_app/domain/models/sitting_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/services/fake_api_client.dart';
import '../../../../testing/fakes/services/fake_external_link_service.dart';
import '../../../../testing/fakes/services/fake_text_store.dart';
import '../../../../testing/models/fake_tests.dart';

void main() {
  late FakeApiClient api;
  late FakePaper paper;
  late SittingRepository sittings;

  setUp(() async {
    api = FakeApiClient();
    final anu = api.students.first;
    const add = (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72);
    paper = anu.papers[9] = FakePaper('Weekly 15', [add, add]);
    final store = FakeTextStore();
    final auth = AuthRepository(
      apiClient: api,
      tokenStorage: TokenStorageService(store),
      lastLoaded: LastLoadedStorageService(store),
      links: FakeExternalLinkService(),
    );
    addTearDown(auth.dispose);
    await auth.login(rollNumber: anu.rollNumber, password: anu.password);
    sittings = SittingRepository(
      apiClient: api,
      server: TestsOnServer(api),
      unsentAnswers: UnsentAnswersStorageService(store),
      phoneKey: PhoneKeyStorageService(store),
      auth: auth,
    );
    addTearDown(sittings.dispose);
  });

  Future<void> answer(int question) async {
    await sittings.saveAnswer(
      testId: 9,
      questionId: question,
      answer: 72,
      timeTakenMs: 1000,
      secondsLeft: 60,
    );
    await pumpEventQueue();
  }

  test('not read, sent, waiting, and a hand-in that waits', () async {
    expect(sittings.statusOf(9), isA<NotReadYet>());
    await sittings.start(9, takeOver: true);
    await answer(1);
    expect(sittings.statusOf(9), isA<AllSent>());
    api.offline = true;
    await answer(2);
    expect(
      sittings.statusOf(9),
      isA<AnswersWait>().having((s) => s.noInternet, 'noInternet', isTrue),
    );
    await sittings.handIn(9, secondsLeft: 50);
    expect(sittings.statusOf(9), isA<HandInWaits>());
    api.offline = false;
    await sittings.sendUnsent();
    expect(sittings.statusOf(9), isA<AllSent>());
    expect(paper.handedIn, isTrue);
  });

  test('handed in elsewhere', () async {
    await sittings.start(9, takeOver: true);
    paper.handedIn = true;
    await answer(1);
    expect(sittings.statusOf(9), isA<HandedInElsewhere>());
  });

  test('moved to another phone with an answer still here: it is lost', () async {
    await sittings.start(9, takeOver: true);
    paper.phoneKey = 'other phone';
    await answer(1);
    expect(
      sittings.statusOf(9),
      isA<OnOtherPhone>().having((s) => s.lostAnswers, 'lostAnswers', isTrue),
    );
  });
}
