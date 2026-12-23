// AOS26: Student app entry point (production server). For a server on this PC,
// run lib/main_development.dart instead.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/dependencies.dart';
import 'config/environment.dart';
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

/// The app's root: the theme, and the first screen for the login state.
class StudentApp extends StatelessWidget {
  const StudentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Abacus Online',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      home: const AuthGate(),
    );
  }
}
