// AOS26: Home and Tests share one copy, and it never crosses to another child.

import 'package:aos_student_app/data/repositories/tests/tests_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/services/fake_api_client.dart';
import '../../../../testing/fakes/services/fake_last_loaded_storage_service.dart';
import '../../../../testing/models/fake_tests.dart';

void main() {
  late FakeApiClient api;
  late FakeLastLoadedStorageService storage;
  late TestsRepository repository;

  setUp(() {
    api = FakeApiClient();
    api.students.first.toTake = [fakeToTake(1, 'Weekly 15')];
    storage = FakeLastLoadedStorageService();
    repository = TestsRepository(apiClient: api, lastLoaded: storage);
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

  test('a copy saved by one login is not given to another', () async {
    await repository.load();
    expect(repository.tests?.toTake.single.name, 'Weekly 15');
    expect(await storage.read('token-1'), isNotNull);
    expect(await storage.read('token-2'), isNull);
    api.session.token = 'token-2';
    expect(repository.tests, isNull);
  });

  test('a copy that cannot be read counts as none', () async {
    storage.text = '{"token":"token-1","tests":{}}';
    expect(await storage.read('token-1'), isNull);
  });
}
