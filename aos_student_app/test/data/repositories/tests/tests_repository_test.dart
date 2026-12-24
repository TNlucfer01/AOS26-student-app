// AOS26: Home and Tests share one copy, and it never crosses to another child.

import 'dart:async';

import 'package:aos_student_app/data/repositories/auth/auth_repository.dart';
import 'package:aos_student_app/data/repositories/sittings/sitting_repository.dart';
import 'package:aos_student_app/data/repositories/sittings/sitting_server.dart';
import 'package:aos_student_app/data/repositories/tests/tests_repository.dart';
import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';
import 'package:aos_student_app/data/services/phone_key_storage_service.dart';
import 'package:aos_student_app/data/services/token_storage_service.dart';
import 'package:aos_student_app/data/services/unsent_answers_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/services/fake_text_store.dart';
import '../../../../testing/fakes/services/fake_api_client.dart';
import '../../../../testing/fakes/services/fake_external_link_service.dart';
import '../../../../testing/models/fake_tests.dart';

/// The server answers while the saved copy is being cleared.
class _SlowToClear extends FakeTextStore {
  _SlowToClear(this.answer);

  final Completer<void> answer;

  @override
  Future<void> delete(String name) async {
    await super.delete(name);
    if (name != LastLoadedStorageService.name) return;
    answer.complete();
    await pumpEventQueue();
  }
}

void main() {
  late FakeApiClient api;
  late FakeTextStore store;
  late AuthRepository auth;
  late TestsRepository repository;

  void openOn(FakeTextStore phone) {
    store = phone;
    final lastLoaded = LastLoadedStorageService(store);
    auth = AuthRepository(
      apiClient: api,
      tokenStorage: TokenStorageService(store),
      lastLoaded: lastLoaded,
      links: FakeExternalLinkService(),
    );
    repository = TestsRepository(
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
  }

  setUp(() {
    api = FakeApiClient();
    api.students.first.toTake = [fakeToTake(1, 'Weekly 15')];
    openOn(FakeTextStore());
    api.session.token = 'token-1';
  });

  test('two asks at once share one call', () {
    expect(identical(repository.load(), repository.load()), isTrue);
  });

  test('an answer that comes after Log out is dropped, not shown or saved', () async {
    final loading = repository.load();
    api.session.token = 'token-2';
    await loading;
    expect(repository.tests, isNull);
    expect(store.lastLoaded, isNull);
  });

  test('an answer that lands during Log out does not save the copy again', () async {
    final held = api.on(Call.tests).held = Completer<void>();
    openOn(_SlowToClear(held));
    final loading = repository.load();
    await auth.logout();
    await loading;
    expect(store.lastLoaded, isNull);
  });

  test('what one login loaded is not given to another', () async {
    await repository.load();
    expect(repository.tests?.toTake.single.name, 'Weekly 15');
    api.session.token = 'token-2';
    expect(repository.tests, isNull);
  });
}
