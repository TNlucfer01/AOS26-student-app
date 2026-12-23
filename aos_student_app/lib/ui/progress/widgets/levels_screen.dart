// AOS26: the Level history on its own page, opened from a message about a new
// Level. Back goes to the message.

import 'package:material_ui/material_ui.dart';

import '../../tests/view_models/tests_viewmodel.dart';
import '../../tests/widgets/tests_view.dart';
import 'levels_view.dart';

class LevelsScreen extends StatelessWidget {
  const LevelsScreen({super.key, required this.viewModel});

  final TestsViewModel viewModel;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Levels')),
    body: TestsView(viewModel: viewModel, builder: (tests) => [LevelsView(tests.levels)]),
  );
}
