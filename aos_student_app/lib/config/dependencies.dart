// AOS26: which services and repositories the app is built from (dependency
// injection with package:provider, as in the Academy app).
//
// Services talk to the outside world (the server, the phone's secure
// storage). Repositories hold the app's data and are what view models use.
// Tests swap the services for the fakes in testing/fakes.

import 'package:flutter/widgets.dart' show BuildContext;
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/repositories/alerts/alerts_repository.dart';
import '../data/repositories/app_update/app_update_repository.dart';
import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/competitions/competitions_repository.dart';
import '../data/repositories/messages/messages_repository.dart';
import '../data/repositories/refresh/refresh.dart';
import '../data/repositories/sittings/dont_disturb.dart';
import '../data/repositories/sittings/sitting_repository.dart';
import '../data/repositories/sittings/sitting_server.dart';
import '../data/repositories/tests/tests_repository.dart';
import '../data/services/api/api_client.dart';
import '../data/services/external_link_service.dart';
import '../data/services/last_loaded_storage_service.dart';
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
];

/// Repositories, and what they keep on the phone, built from whichever services
/// are provided above them.
List<SingleChildWidget> repositories() => [
  Provider(create: (context) => TokenStorageService(context.read<TextStore>())),
  Provider(create: (context) => LastLoadedStorageService(context.read<TextStore>())),
  Provider(create: (context) => PhoneKeyStorageService(context.read<TextStore>())),
  Provider(create: (context) => UnsentAnswersStorageService(context.read<TextStore>())),
  ChangeNotifierProvider<AuthRepository>(
    create: (context) => AuthRepository(
      apiClient: context.read<ApiClient>(),
      tokenStorage: context.read<TokenStorageService>(),
      lastLoaded: context.read<LastLoadedStorageService>(),
      links: context.read<ExternalLinkService>(),
    )..start(),
  ),
  ChangeNotifierProvider<AlertsRepository>(
    create: (context) => AlertsRepository(
      apiClient: context.read<ApiClient>(),
      alerts: context.read<PhoneAlertService>(),
      auth: context.read<AuthRepository>(),
    ),
  ),
  ChangeNotifierProvider<AppUpdateRepository>(
    create: (context) => AppUpdateRepository(
      apiClient: context.read<ApiClient>(),
      links: context.read<ExternalLinkService>(),
    ),
  ),
  ChangeNotifierProvider<MessagesRepository>(
    create: (context) => MessagesRepository(apiClient: context.read<ApiClient>()),
  ),
  ChangeNotifierProvider<CompetitionsRepository>(
    create: (context) => CompetitionsRepository(
      apiClient: context.read<ApiClient>(),
      sittings: _sittings(context, ExamsOnServer(context.read<ApiClient>())),
    ),
  ),
  ChangeNotifierProvider<TestsRepository>(
    create: (context) => TestsRepository(
      apiClient: context.read<ApiClient>(),
      lastLoaded: context.read<LastLoadedStorageService>(),
      auth: context.read<AuthRepository>(),
      sittings: _sittings(context, TestsOnServer(context.read<ApiClient>())),
    ),
  ),
  Provider<DontDisturb>(
    create: (context) => DontDisturb(
      tests: context.read<TestsRepository>(),
      competitions: context.read<CompetitionsRepository>(),
    ),
  ),
  Provider<Refresh>(
    create: (context) => Refresh(
      auth: context.read<AuthRepository>(),
      joined: [
        Joined(context.read<TestsRepository>().load),
        Joined(context.read<MessagesRepository>().load),
        Joined(context.read<CompetitionsRepository>().load),
        Joined(
          context.read<AppUpdateRepository>().check,
          on: const [Moment.homeLoads, Moment.cameBack],
        ),
        // After a Log out without internet the phone's alerts still have to stop.
        Joined(
          context.read<AlertsRepository>().sync,
          on: const [Moment.cameBack],
          loggedOutToo: true,
        ),
      ],
    ),
  ),
];

SittingRepository _sittings(BuildContext context, SittingServer server) => SittingRepository(
  apiClient: context.read<ApiClient>(),
  server: server,
  unsentAnswers: context.read<UnsentAnswersStorageService>(),
  phoneKey: context.read<PhoneKeyStorageService>(),
  auth: context.read<AuthRepository>(),
);
