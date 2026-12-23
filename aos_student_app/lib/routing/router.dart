// AOS26: builds the screens opened by name (Navigator.pushNamed).
//
// The first screen is chosen by the login state (ui/startup/widgets/
// auth_gate.dart); everything opened on top of it is listed here, so each
// screen gets its view model from the repositories in one place.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/tests/tests_repository.dart';
import '../data/services/external_link_service.dart';
import '../ui/core/ui/owned_viewmodel.dart';
import '../ui/marks/view_models/every_question_viewmodel.dart';
import '../ui/marks/view_models/marks_viewmodel.dart';
import '../ui/marks/widgets/every_question_screen.dart';
import '../ui/marks/widgets/marks_screen.dart';
import '../ui/profile/view_models/profile_viewmodel.dart';
import '../ui/profile/widgets/profile_screen.dart';
import '../ui/take_test/view_models/take_test_viewmodel.dart';
import '../ui/take_test/widgets/take_test_screen.dart';
import 'routes.dart';

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  if (settings.name == Routes.profile) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => OwnedViewModel(
        create: (c) => ProfileViewModel(
          authRepository: c.read<AuthRepository>(),
          testsRepository: c.read<TestsRepository>(),
          links: c.read<ExternalLinkService>(),
        ),
        builder: (vm) => ProfileScreen(viewModel: vm),
      ),
    );
  }
  if (Routes.takeTestIdIn(settings.name) case final id?) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => OwnedViewModel(
        create: (c) => TakeTestViewModel(testsRepository: c.read<TestsRepository>(), testId: id),
        builder: (vm) => TakeTestScreen(viewModel: vm),
      ),
    );
  }
  if (Routes.marksIdIn(settings.name) case final id?) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => OwnedViewModel(
        create: (c) => MarksViewModel(testsRepository: c.read<TestsRepository>(), testId: id),
        builder: (vm) => MarksScreen(viewModel: vm),
      ),
    );
  }
  if (Routes.everyQuestionIdIn(settings.name) case final id?) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => OwnedViewModel(
        create: (c) =>
            EveryQuestionViewModel(testsRepository: c.read<TestsRepository>(), testId: id),
        builder: (vm) => EveryQuestionScreen(viewModel: vm),
      ),
    );
  }
  return null;
}
