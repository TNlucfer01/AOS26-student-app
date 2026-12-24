// AOS26: what loads again at each moment.

import 'package:aos_student_app/data/repositories/auth/auth_repository.dart';
import 'package:aos_student_app/data/repositories/refresh/refresh.dart';
import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';
import 'package:aos_student_app/data/services/token_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../testing/fakes/services/fake_api_client.dart';
import '../../../../testing/fakes/services/fake_external_link_service.dart';
import '../../../../testing/fakes/services/fake_text_store.dart';

void main() {
  test('each asks again at its own moments, and only with a login', () async {
    final asked = <String>[];
    Future<void> Function() ask(String name) =>
        () async => asked.add(name);
    final store = FakeTextStore();
    final auth = AuthRepository(
      apiClient: FakeApiClient(),
      tokenStorage: TokenStorageService(store),
      lastLoaded: LastLoadedStorageService(store),
      links: FakeExternalLinkService(),
    );
    addTearDown(auth.dispose);
    final refresh = Refresh(
      auth: auth,
      joined: [
        Joined(ask('tests')),
        Joined(ask('version'), on: const [Moment.homeLoads, Moment.cameBack]),
        Joined(ask('alerts'), on: const [Moment.cameBack], loggedOutToo: true),
      ],
    );

    refresh.now(Moment.cameBack);
    expect(asked, ['alerts']);
    await auth.login(rollNumber: 'AB10042', password: 'anu password');
    for (final (moment, names) in [
      (Moment.homeLoads, ['tests', 'version']),
      (Moment.cameBack, ['tests', 'version', 'alerts']),
      (Moment.alertArrived, ['tests']),
    ]) {
      asked.clear();
      refresh.now(moment);
      expect(asked, names, reason: moment.name);
    }
  });
}
