// AOS26: Student app entry point (production server). For a server on this PC,
// run lib/main_development.dart instead.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/dependencies.dart';
import 'config/environment.dart';
import 'data/repositories/alerts/alerts_repository.dart';
import 'data/repositories/auth/auth_repository.dart';
import 'routing/router.dart';
import 'routing/routes.dart';
import 'ui/core/themes/app_theme.dart';
import 'ui/startup/widgets/auth_gate.dart';

void main() => runStudentApp(apiBaseUrl: Environment.productionApiUrl);

void runStudentApp({required String apiBaseUrl}) {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ...remoteServices(apiBaseUrl: apiBaseUrl),
        ...repositories(),
      ],
      child: const StudentApp(),
    ),
  );
}

/// The app's root: the theme, the first screen for the login state, and the
/// screens opened by name.
class StudentApp extends StatefulWidget {
  const StudentApp({super.key});

  @override
  State<StudentApp> createState() => _StudentAppState();
}

class _StudentAppState extends State<StudentApp> {
  final _navigator = GlobalKey<NavigatorState>();
  late final AuthRepository _auth = context.read<AuthRepository>();
  late final AlertsRepository _alerts = context.read<AlertsRepository>();

  @override
  void initState() {
    super.initState();
    _auth.addListener(_onAuthChanged);
    _alerts.addListener(_openPressedAlert);
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _alerts.removeListener(_openPressedAlert);
    super.dispose();
  }

  /// On Log out or an ended login, close every screen opened on top, so the
  /// login screen shows.
  void _onAuthChanged() {
    if (_auth.status != AuthStatus.loggedIn) {
      _navigator.currentState?.popUntil((route) => route.isFirst);
    }
    _openPressedAlert();
  }

  /// Opens the message of a pressed alert, once somebody is logged in.
  void _openPressedAlert() {
    final navigator = _navigator.currentState;
    if (navigator == null || _auth.status != AuthStatus.loggedIn) return;
    final messageId = _alerts.takePressed();
    if (messageId == null) return;
    Route<dynamic>? top;
    navigator.popUntil((route) {
      top = route;
      return true; // only looks, closes nothing
    });
    // Never over a running test or exam: the message waits at the bell.
    final name = top?.settings.name;
    final inTest = Routes.takeTestIdIn(name) != null || Routes.sitExamIdIn(name) != null;
    if (inTest && top?.popDisposition == RoutePopDisposition.doNotPop) return;
    navigator.pushNamed(Routes.message(messageId));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigator,
      title: 'Abacus Online',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      home: const AuthGate(),
      onGenerateRoute: onGenerateRoute,
    );
  }
}
