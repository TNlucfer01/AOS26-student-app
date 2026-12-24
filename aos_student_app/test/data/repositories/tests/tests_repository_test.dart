// AOS26: Home and Tests share one copy, and it never crosses to another child.

import 'dart:async';

import 'package:aos_student_app/data/repositories/auth/auth_repository.dart';
import 'package:aos_student_app/data/repositories/tests/tests_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/services/fake_api_client.dart';
import '../../../../testing/fakes/services/fake_external_link_service.dart';
import '../../../../testing/fakes/services/fake_last_loaded_storage_service.dart';
import '../../../../testing/fakes/services/fake_phone_key_storage_service.dart';
import '../../../../testing/fakes/services/fake_unsent_answers_storage_service.dart';
import '../../../../testing/fakes/services/fake_token_storage_service.dart';
import '../../../../testing/models/fake_tests.dart';

/// The server answers while this is clearing.
class _SlowToClear extends FakeLastLoadedStorageService {
  _SlowToClear(this.answer);

  final Completer<void> answer;

  @override
  Future<void> clearText() async {
    await super.clearText();
    answer.complete();
    await pumpEventQueue();
  }
}

void main() {
  late FakeApiClient api;
  late FakeLastLoadedStorageService storage;
  late TestsRepository repository;

  AuthRepository authOn(FakeLastLoadedStorageService lastLoaded) => AuthRepository(
    apiClient: api,
    tokenStorage: FakeTokenStorageService(),
    lastLoaded: lastLoaded,
    links: FakeExternalLinkService(),
  );

  setUp(() {
    api = FakeApiClient();
    api.students.first.toTake = [fakeToTake(1, 'Weekly 15')];
    storage = FakeLastLoadedStorageService();
    repository = TestsRepository(
      apiClient: api,
      lastLoaded: storage,
      unsentAnswers: FakeUnsentAnswersStorageService(),
      phoneKey: FakePhoneKeyStorageService(),
      auth: authOn(storage),
    );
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
    expect(storage.text, isNull);
  });

  test('an answer that lands during Log out does not save the copy again', () async {
    final held = api.on(Call.tests).held = Completer<void>();
    final slow = _SlowToClear(held);
    final auth = authOn(slow);
    repository = TestsRepository(
      apiClient: api,
      lastLoaded: slow,
      unsentAnswers: FakeUnsentAnswersStorageService(),
      phoneKey: FakePhoneKeyStorageService(),
      auth: auth,
    );
    final loading = repository.load();
    await auth.logout();
    await loading;
    expect(slow.text, isNull);
  });

  test('what one login loaded is not given to another', () async {
    await repository.load();
    expect(repository.tests?.toTake.single.name, 'Weekly 15');
    api.session.token = 'token-2';
    expect(repository.tests, isNull);
  });
}
