// AOS26: which services and repositories the app is built from (dependency
// injection with package:provider, as in the Academy app).
//
// Services talk to the outside world (the server, the phone's secure
// storage). Repositories hold the app's data and are what view models use.
// Tests swap the services for the fakes in testing/fakes.

import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/repositories/alerts/alerts_repository.dart';
import '../data/repositories/app_update/app_update_repository.dart';
import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/competitions/competitions_repository.dart';
import '../data/repositories/login_link/login_link_repository.dart';
import '../data/repositories/messages/messages_repository.dart';
import '../data/repositories/refresh/refresh.dart';
import '../data/repositories/sittings/dont_disturb.dart';
import '../data/repositories/sittings/sitting_repository.dart';
import '../data/repositories/sittings/sitting_server.dart';
import '../data/repositories/tests/tests_repository.dart';
import '../data/services/api/api_client.dart';
import '../data/services/external_link_service.dart';
import '../data/services/last_loaded_storage_service.dart';
import '../data/services/login_link_service.dart';
import '../data/services/phone_alert_service.dart';
import '../data/services/phone_key_storage_service.dart';
import '../data/services/text_store.dart';
import '../data/services/token_storage_service.dart';
import '../data/services/unsent_answers_storage_service.dart';

/// Services for a real phone, talking to the server at [apiBaseUrl].
List<SingleChildWidget> remoteServices({required String apiBaseUrl}) => [
  Provider<ApiClient>(create: (_) => ApiClient(baseUrl: apiBaseUrl)),
  Provider<TextStore>(create: (_) => SecureTextStore()),
  Provider<ExternalLinkService>(create: (_) => UrlLauncherLinkService()),
  Provider<PhoneAlertService>(create: (_) => FirebasePhoneAlertService()),
  Provider<LoginLinkService>(create: (_) => AndroidLoginLinkService()),
];

/// Every repository, wired together from the 5 services. The app gives them to
/// its pages through [repositories]; a test without widgets makes its own.
class Repositories {
  Repositories({
    required this.api,
    required this._store,
    required this._links,
    required this._alerts,
    required this._pressedLinks,
  });

  final ApiClient api;
  final TextStore _store;
  final ExternalLinkService _links;
  final PhoneAlertService _alerts;
  final LoginLinkService _pressedLinks;

  late final _lastLoaded = LastLoadedStorageService(_store);
  late final _unsentAnswers = UnsentAnswersStorageService(_store);
  late final _phoneKey = PhoneKeyStorageService(_store);

  late final auth = AuthRepository(
    apiClient: api,
    tokenStorage: TokenStorageService(_store),
    lastLoaded: _lastLoaded,
    links: _links,
  );
  late final alerts = AlertsRepository(apiClient: api, alerts: _alerts, auth: auth);
  late final loginLink = LoginLinkRepository(links: _pressedLinks, auth: auth);
  late final appUpdate = AppUpdateRepository(apiClient: api, links: _links);
  late final messages = MessagesRepository(apiClient: api);
  late final competitions = CompetitionsRepository(
    apiClient: api,
    sittings: _sittings(ExamsOnServer(api)),
  );
  late final tests = TestsRepository(
    apiClient: api,
    lastLoaded: _lastLoaded,
    auth: auth,
    sittings: _sittings(TestsOnServer(api)),
  );
  late final dontDisturb = DontDisturb(tests: tests, competitions: competitions);
  late final refresh = Refresh(
    auth: auth,
    joined: [
      Joined(tests.list.load),
      Joined(messages.list.load),
      Joined(competitions.list.load),
      Joined(appUpdate.check, on: const [Moment.homeLoads, Moment.cameBack]),
      // After a Log out without internet the phone's alerts still have to stop.
      Joined(alerts.sync, on: const [Moment.cameBack], loggedOutToo: true),
    ],
  );

  SittingRepository _sittings(SittingServer server) => SittingRepository(
    apiClient: api,
    server: server,
    unsentAnswers: _unsentAnswers,
    phoneKey: _phoneKey,
    auth: auth,
  );

  void dispose() {
    tests.dispose();
    competitions.dispose();
    messages.dispose();
    appUpdate.dispose();
    alerts.dispose();
    loginLink.dispose();
    auth.dispose();
  }
}

/// The repositories for the pages, built from whichever services are provided
/// above them. [Repositories] closes them all.
List<SingleChildWidget> repositories() => [
  Provider<Repositories>(
    create: (context) => Repositories(
      api: context.read<ApiClient>(),
      store: context.read<TextStore>(),
      links: context.read<ExternalLinkService>(),
      alerts: context.read<PhoneAlertService>(),
      pressedLinks: context.read<LoginLinkService>(),
    )..auth.start(),
    dispose: (_, all) => all.dispose(),
  ),
  ListenableProvider<AuthRepository>(create: (c) => c.read<Repositories>().auth),
  ListenableProvider<AlertsRepository>(create: (c) => c.read<Repositories>().alerts),
  ListenableProvider<LoginLinkRepository>(create: (c) => c.read<Repositories>().loginLink),
  ListenableProvider<AppUpdateRepository>(create: (c) => c.read<Repositories>().appUpdate),
  ListenableProvider<MessagesRepository>(create: (c) => c.read<Repositories>().messages),
  ListenableProvider<CompetitionsRepository>(create: (c) => c.read<Repositories>().competitions),
  ListenableProvider<TestsRepository>(create: (c) => c.read<Repositories>().tests),
  Provider<DontDisturb>(create: (c) => c.read<Repositories>().dontDisturb),
  Provider<Refresh>(create: (c) => c.read<Repositories>().refresh),
];
