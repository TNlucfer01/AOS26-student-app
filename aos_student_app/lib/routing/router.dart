// AOS26: builds the screens opened by name (Navigator.pushNamed).
//
// The first screen is chosen by the login state (ui/startup/widgets/
// auth_gate.dart); everything opened on top of it is listed here, so each
// screen gets its view model from the repositories in one place.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/repositories/auth/auth_repository.dart';
import '../data/repositories/competitions/competitions_repository.dart';
import '../data/repositories/messages/messages_repository.dart';
import '../data/repositories/tests/tests_repository.dart';
import '../ui/competitions/view_models/competitions_viewmodel.dart';
import '../ui/competitions/widgets/competition_screen.dart';
import '../ui/core/ui/owned_viewmodel.dart';
import '../ui/marks/view_models/every_question_viewmodel.dart';
import '../ui/marks/view_models/marks_viewmodel.dart';
import '../ui/marks/widgets/every_question_screen.dart';
import '../ui/marks/widgets/marks_screen.dart';
import '../ui/messages/view_models/message_viewmodel.dart';
import '../ui/messages/view_models/messages_viewmodel.dart';
import '../ui/messages/widgets/message_screen.dart';
import '../ui/messages/widgets/messages_screen.dart';
import '../ui/profile/view_models/profile_viewmodel.dart';
import '../ui/profile/widgets/profile_screen.dart';
import '../ui/progress/widgets/levels_screen.dart';
import '../ui/take_test/view_models/take_test_viewmodel.dart';
import '../ui/take_test/widgets/take_test_screen.dart';
import '../ui/tests/view_models/tests_viewmodel.dart';
import 'routes.dart';

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  if (settings.name == Routes.profile) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => OwnedViewModel(
        create: (c) => ProfileViewModel(
          authRepository: c.read<AuthRepository>(),
          testsRepository: c.read<TestsRepository>(),
        ),
        builder: (vm) => ProfileScreen(viewModel: vm),
      ),
    );
  }
  if (settings.name == Routes.levels) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => OwnedViewModel(
        create: (c) => TestsViewModel(testsRepository: c.read<TestsRepository>()),
        builder: (vm) => LevelsScreen(viewModel: vm),
      ),
    );
  }
  if (settings.name == Routes.messages) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => OwnedViewModel(
        create: (c) => MessagesViewModel(messagesRepository: c.read<MessagesRepository>()),
        builder: (vm) => MessagesScreen(viewModel: vm),
      ),
    );
  }
  if (Routes.messageIdIn(settings.name) case final id?) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => OwnedViewModel(
        create: (c) => MessageViewModel(
          messagesRepository: c.read<MessagesRepository>(),
          testsRepository: c.read<TestsRepository>(),
          messageId: id,
        ),
        builder: (vm) => MessageScreen(viewModel: vm),
      ),
    );
  }
  if (Routes.competitionIdIn(settings.name) case final id?) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => OwnedViewModel(
        create: (c) => CompetitionsViewModel(
          competitionsRepository: c.read<CompetitionsRepository>(),
          testsRepository: c.read<TestsRepository>(),
        ),
        builder: (vm) => CompetitionScreen(viewModel: vm, competitionId: id),
      ),
    );
  }
  if (Routes.sitExamIdIn(settings.name) case final id?) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => OwnedViewModel(
        create: (c) => TakeTestViewModel.exam(
          competitionsRepository: c.read<CompetitionsRepository>(),
          competitionId: id,
        ),
        builder: (vm) => TakeTestScreen(viewModel: vm),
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
