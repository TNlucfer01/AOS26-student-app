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
import '../data/repositories/messages/messages_repository.dart';
import '../data/repositories/tests/tests_repository.dart';
import '../data/services/api/api_client.dart';
import '../data/services/external_link_service.dart';
import '../data/services/last_loaded_storage_service.dart';
import '../data/services/phone_alert_service.dart';
import '../data/services/phone_key_storage_service.dart';
import '../data/services/token_storage_service.dart';
import '../data/services/unsent_answers_storage_service.dart';

/// Services for a real phone, talking to the server at [apiBaseUrl].
List<SingleChildWidget> remoteServices({required String apiBaseUrl}) => [
  Provider<ApiClient>(create: (_) => ApiClient(baseUrl: apiBaseUrl)),
  Provider<TokenStorageService>(create: (_) => SecureTokenStorageService()),
  Provider<LastLoadedStorageService>(create: (_) => SecureLastLoadedStorageService()),
  Provider<PhoneKeyStorageService>(create: (_) => SecurePhoneKeyStorageService()),
  Provider<UnsentAnswersStorageService>(create: (_) => SecureUnsentAnswersStorageService()),
  Provider<ExternalLinkService>(create: (_) => UrlLauncherLinkService()),
  Provider<PhoneAlertService>(create: (_) => FirebasePhoneAlertService()),
];

/// Repositories, built from whichever services are provided above them.
List<SingleChildWidget> repositories() => [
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
      unsentAnswers: context.read<UnsentAnswersStorageService>(),
      phoneKey: context.read<PhoneKeyStorageService>(),
      auth: context.read<AuthRepository>(),
    ),
  ),
  ChangeNotifierProvider<TestsRepository>(
    create: (context) => TestsRepository(
      apiClient: context.read<ApiClient>(),
      lastLoaded: context.read<LastLoadedStorageService>(),
      unsentAnswers: context.read<UnsentAnswersStorageService>(),
      phoneKey: context.read<PhoneKeyStorageService>(),
      auth: context.read<AuthRepository>(),
    ),
  ),
];
