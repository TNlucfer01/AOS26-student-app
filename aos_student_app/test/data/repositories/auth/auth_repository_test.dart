// AOS26: the auth repository keeps the login on the phone until Log out, and
// keeps it when the server is only away.

import 'package:aos_student_app/data/repositories/auth/auth_repository.dart';
import 'package:aos_student_app/data/services/api/api_exception.dart';
import 'package:aos_student_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/services/fake_api_client.dart';
import '../../../../testing/fakes/services/fake_external_link_service.dart';
import '../../../../testing/fakes/services/fake_last_loaded_storage_service.dart';
import '../../../../testing/fakes/services/fake_token_storage_service.dart';

void main() {
  late FakeApiClient api;
  late FakeTokenStorageService tokens;

  AuthRepository newRepository() => AuthRepository(
    apiClient: api,
    tokenStorage: tokens,
    lastLoaded: FakeLastLoadedStorageService(),
    links: FakeExternalLinkService(),
  );

  setUp(() {
    api = FakeApiClient();
    tokens = FakeTokenStorageService();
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
    tokens.token = 'token-1';
    api.offline = true;
    final auth = newRepository();
    await auth.start();
    expect(auth.status, AuthStatus.offline);
    expect(tokens.token, 'token-1');
  });

  test('a token the server no longer knows is forgotten', () async {
    tokens.token = 'token-99';
    final auth = newRepository();
    await auth.start();
    expect(auth.status, AuthStatus.loggedOut);
    expect(tokens.token, isNull);
  });

  test('storage that cannot be read shows the login page', () async {
    tokens.broken = true;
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
    expect(auth.endedReason?.code, ApiErrorCodes.studentArchived);
    expect(tokens.token, isNull);
  });
}
