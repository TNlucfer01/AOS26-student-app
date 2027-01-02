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

/// A new page needs its name in routes.dart and a row here.
final _pages = <String, Widget Function(int id)>{
  Routes.profile: (_) => OwnedViewModel(
    create: (c) => ProfileViewModel(authRepository: c.read<AuthRepository>()),
    builder: (vm) => ProfileScreen(viewModel: vm),
  ),
  Routes.levels: (_) => OwnedViewModel(
    create: (c) => TestsViewModel(testsRepository: c.read<TestsRepository>()),
    builder: (vm) => LevelsScreen(viewModel: vm),
  ),
  Routes.messages: (_) => OwnedViewModel(
    create: (c) => MessagesViewModel(messagesRepository: c.read<MessagesRepository>()),
    builder: (vm) => MessagesScreen(viewModel: vm),
  ),
  '/messages/:id': _message,
  '/messages/:id/go': (id) => _message(id, goesOn: true),
  '/competitions/:id': (id) => OwnedViewModel(
    create: (c) => CompetitionsViewModel(
      competitionsRepository: c.read<CompetitionsRepository>(),
      auth: c.read<AuthRepository>(),
    ),
    builder: (vm) => CompetitionScreen(viewModel: vm, competitionId: id),
  ),
  '/competitions/:id/exam': (id) => OwnedViewModel(
    create: (c) => TakeTestViewModel.exam(
      competitionsRepository: c.read<CompetitionsRepository>(),
      competitionId: id,
    ),
    builder: (vm) => TakeTestScreen(viewModel: vm),
  ),
  '/tests/:id': (id) => OwnedViewModel(
    create: (c) => TakeTestViewModel(testsRepository: c.read<TestsRepository>(), testId: id),
    builder: (vm) => TakeTestScreen(viewModel: vm),
  ),
  '/tests/:id/marks': (id) => OwnedViewModel(
    create: (c) => MarksViewModel(testsRepository: c.read<TestsRepository>(), testId: id),
    builder: (vm) => MarksScreen(viewModel: vm),
  ),
  '/tests/:id/questions': _questions,
  '/tests/:id/not-right': (id) => _questions(id, onNotRight: true),
};

Widget _message(int id, {bool goesOn = false}) => OwnedViewModel(
  create: (c) => MessageViewModel(
    messagesRepository: c.read<MessagesRepository>(),
    testsRepository: c.read<TestsRepository>(),
    messageId: id,
    goesOn: goesOn,
  ),
  builder: (vm) => MessageScreen(viewModel: vm),
);

Widget _questions(int id, {bool onNotRight = false}) => OwnedViewModel(
  create: (c) => EveryQuestionViewModel(
    testsRepository: c.read<TestsRepository>(),
    testId: id,
    onNotRight: onNotRight,
  ),
  builder: (vm) => EveryQuestionScreen(viewModel: vm),
);

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  for (final MapEntry(key: pattern, value: page) in _pages.entries) {
    if (Routes.match(pattern, settings.name) case final id?) {
      return MaterialPageRoute<void>(settings: settings, builder: (_) => page(id));
    }
  }
  return null;
}
