// AOS26: the auth repository keeps the login on the phone until Log out, and
// keeps it when the server is only away.

import 'package:aos_student_app/data/repositories/auth/auth_repository.dart';
import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';
import 'package:aos_student_app/data/services/token_storage_service.dart';
import 'package:aos_student_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/services/fake_api_client.dart';
import '../../../../testing/fakes/services/fake_external_link_service.dart';
import '../../../../testing/fakes/services/fake_text_store.dart';

void main() {
  late FakeApiClient api;
  late FakeTextStore store;

  AuthRepository newRepository() => AuthRepository(
    apiClient: api,
    tokenStorage: TokenStorageService(store),
    lastLoaded: LastLoadedStorageService(store),
    links: FakeExternalLinkService(),
  );

  setUp(() {
    api = FakeApiClient();
    store = FakeTextStore();
  });

  test('no saved token: logged out', () async {
    final auth = newRepository();
    await auth.start();
    expect(auth.status, AuthStatus.loggedOut);
  });

  test('login keeps the token; a new start finds it again', () async {
    final first = newRepository();
    expect(await first.login(rollNumber: 'AB10042', password: 'anu password'), isA<Ok<void>>());
    expect(first.status, AuthStatus.loggedIn);

    final again = newRepository();
    await again.start();
    expect(again.status, AuthStatus.loggedIn);
    expect(again.student?.name, 'Anu Kumar');
  });

  test('server away: offline, and the token is kept', () async {
    store.texts[TokenStorageService.name] = 'token-1';
    api.offline = true;
    final auth = newRepository();
    await auth.start();
    expect(auth.status, AuthStatus.offline);
    expect(store.token, 'token-1');
  });

  test('a token the server no longer knows is forgotten', () async {
    store.texts[TokenStorageService.name] = 'token-99';
    final auth = newRepository();
    await auth.start();
    expect(auth.status, AuthStatus.loggedOut);
    expect(store.token, isNull);
  });

  test('storage that cannot be read shows the login page', () async {
    store.broken = true;
    final auth = newRepository();
    await auth.start();
    expect(auth.status, AuthStatus.loggedOut);
  });

  test('a refusal in the middle of using the app logs out with the reason', () async {
    final auth = newRepository();
    await auth.login(rollNumber: 'AB10042', password: 'anu password');
    api.students.first.archived = true;
    await api.getMe();
    await pumpEventQueue();
    expect(auth.status, AuthStatus.loggedOut);
    expect(auth.endedReason?.message, contains('academy'));
    expect(store.token, isNull);
  });

  test('the app closes during Log in: the late answer does no harm', () async {
    final auth = newRepository();
    final login = auth.login(rollNumber: 'AB10042', password: 'anu password');
    auth.dispose();
    await login;
  });
}
