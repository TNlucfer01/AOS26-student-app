// AOS26: which first screen shows for the login state: checking, login, the
// tabs, or Try again when the server can't be reached.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../auth/login/view_models/login_viewmodel.dart';
import '../../auth/login/widgets/login_screen.dart';
import '../../core/ui/owned_viewmodel.dart';
import '../../home/view_models/home_viewmodel.dart';
import '../../home/widgets/home_screen.dart';
import '../../shell/widgets/app_shell.dart';
import '../view_models/offline_viewmodel.dart';
import 'checking_screen.dart';
import 'offline_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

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
      AuthStatus.loggedIn => OwnedViewModel<HomeViewModel>(
        create: (c) => HomeViewModel(authRepository: c.read<AuthRepository>()),
        builder: (vm) => AppShell(screens: {AppTab.home: HomeScreen(viewModel: vm)}),
      ),
      AuthStatus.offline => OwnedViewModel<OfflineViewModel>(
        create: (c) => OfflineViewModel(authRepository: c.read<AuthRepository>()),
        builder: (vm) => OfflineScreen(viewModel: vm),
      ),
    };
  }
}
