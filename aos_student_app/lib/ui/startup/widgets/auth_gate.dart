// AOS26: which first screen shows for the login state: checking, login, the
// tabs, or Try again when the server can't be reached.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/alerts/alerts_repository.dart';
import '../../../data/repositories/app_update/app_update_repository.dart';
import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/repositories/competitions/competitions_repository.dart';
import '../../../data/repositories/messages/messages_repository.dart';
import '../../../data/repositories/tests/tests_repository.dart';
import '../../auth/login/view_models/login_viewmodel.dart';
import '../../auth/login/widgets/login_screen.dart';
import '../../competitions/view_models/competitions_viewmodel.dart';
import '../../competitions/widgets/competitions_screen.dart';
import '../../core/ui/owned_viewmodel.dart';
import '../../home/view_models/home_viewmodel.dart';
import '../../home/widgets/home_screen.dart';
import '../../progress/view_models/progress_viewmodel.dart';
import '../../progress/widgets/progress_screen.dart';
import '../../shell/view_models/bell_viewmodel.dart';
import '../../shell/view_models/shell_viewmodel.dart';
import '../../shell/widgets/app_shell.dart';
import '../../shell/widgets/app_tab.dart';
import '../../shell/widgets/tab_icons.dart';
import '../../tests/view_models/tests_viewmodel.dart';
import '../../tests/widgets/tests_screen.dart';
import '../view_models/offline_viewmodel.dart';
import 'checking_screen.dart';
import 'offline_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<void> _alerts;

  @override
  void initState() {
    super.initState();
    // Coming back to the app: load again. It also ends an Archived login.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _load();
        context.read<AlertsRepository>().sync();
        if (_loggedIn) context.read<AppUpdateRepository>().check();
      },
    );
    _alerts = context.read<AlertsRepository>().arrived.listen((_) => _load());
  }

  bool get _loggedIn => context.read<AuthRepository>().status == AuthStatus.loggedIn;

  void _load() {
    if (!_loggedIn) return; // nobody knows yet whose answers to send
    context.read<TestsRepository>().load();
    context.read<MessagesRepository>().load();
    context.read<CompetitionsRepository>().load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _alerts.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild only when the login state changes, so each screen keeps its
    // view model while it shows.
    final status = context.select<AuthRepository, AuthStatus>((auth) => auth.status);
    return switch (status) {
      AuthStatus.checking => const CheckingScreen(),
      AuthStatus.loggedOut => OwnedViewModel<LoginViewModel>(
        create: (c) => LoginViewModel(authRepository: c.read<AuthRepository>()),
        builder: (vm) => LoginScreen(viewModel: vm),
      ),
      AuthStatus.loggedIn => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ShellViewModel()),
          ChangeNotifierProvider(
            create: (c) => BellViewModel(messagesRepository: c.read<MessagesRepository>()),
          ),
          ChangeNotifierProvider(
            create: (c) => HomeViewModel(
              authRepository: c.read<AuthRepository>(),
              testsRepository: c.read<TestsRepository>(),
              messagesRepository: c.read<MessagesRepository>(),
              competitionsRepository: c.read<CompetitionsRepository>(),
              appUpdateRepository: c.read<AppUpdateRepository>(),
            ),
          ),
          ChangeNotifierProvider(
            create: (c) => TestsViewModel(testsRepository: c.read<TestsRepository>()),
          ),
          ChangeNotifierProvider(
            create: (c) => CompetitionsViewModel(
              competitionsRepository: c.read<CompetitionsRepository>(),
              testsRepository: c.read<TestsRepository>(),
            ),
          ),
          ChangeNotifierProvider(
            create: (c) => ProgressViewModel(testsRepository: c.read<TestsRepository>()),
          ),
        ],
        builder: (context, _) {
          final icons = TabIcons(viewModel: context.read<BellViewModel>());
          return AppShell(
            viewModel: context.read<ShellViewModel>(),
            screens: {
              AppTab.home: HomeScreen(viewModel: context.read<HomeViewModel>(), icons: icons),
              AppTab.tests: TestsScreen(viewModel: context.read<TestsViewModel>(), icons: icons),
              AppTab.competitions: CompetitionsScreen(
                viewModel: context.read<CompetitionsViewModel>(),
                icons: icons,
              ),
              AppTab.progress: ProgressScreen(
                viewModel: context.read<ProgressViewModel>(),
                icons: icons,
              ),
            },
          );
        },
      ),
      AuthStatus.offline => OwnedViewModel<OfflineViewModel>(
        create: (c) => OfflineViewModel(authRepository: c.read<AuthRepository>()),
        builder: (vm) => OfflineScreen(viewModel: vm),
      ),
    };
  }
}
