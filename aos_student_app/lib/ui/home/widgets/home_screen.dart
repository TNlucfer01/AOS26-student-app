// AOS26: Home (H-1, H-4 to H-7): who is logged in and their Level, the test to
// take first, and the last result.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/section_title.dart';
import '../../tests/widgets/test_cards.dart';
import '../../tests/widgets/tests_view.dart';
import '../view_models/home_viewmodel.dart';
import 'level_rod.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) => Scaffold(
    // No bar of its own: this only colours the phone's status bar.
    appBar: AppBar(toolbarHeight: 0),
    body: TestsView(
      viewModel: viewModel,
      header: () => _Header(viewModel: viewModel),
      builder: _page,
      footer: _LogOut(viewModel: viewModel),
    ),
  );

  List<Widget> _page(StudentTests tests) {
    final next = tests.toTake.firstOrNull;
    final last = tests.lastResult;
    return [
      if (next != null)
        TestToTakeCard(next, offline: viewModel.offline)
      else
        const EmptyState(
          icon: Icons.assignment_outlined,
          title: 'No tests right now',
          body: 'When your academy sends a test, it shows here.',
        ),
      if (last != null) ...[
        const SectionTitle('Last result'),
        AppCard(padding: EdgeInsets.zero, child: FinishedTestRow(last)),
      ],
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final student = viewModel.student;
    return Container(
      color: AppColors.bgBrand,
      padding: const EdgeInsets.all(AppSizes.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            student.academyName,
            style: AppText.secondary.copyWith(color: AppColors.textOnBrand),
          ),
          const SizedBox(height: AppSizes.space1),
          Text(
            'Hi, ${student.shortName}',
            style: AppText.title.copyWith(color: AppColors.textOnBrand),
          ),
          const SizedBox(height: AppSizes.space4),
          Text(student.levelName, style: AppText.heading.copyWith(color: AppColors.textOnBrand)),
          const SizedBox(height: AppSizes.space2),
          LevelRod(level: student.level),
        ],
      ),
    );
  }
}

class _LogOut extends StatelessWidget {
  const _LogOut({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSizes.space4),
    child: ListenableBuilder(
      listenable: viewModel.logout,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton(
            key: const Key('logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textDanger,
              backgroundColor: AppColors.bgSurface,
            ),
            onPressed: viewModel.logout.running ? null : viewModel.logout.execute,
            child: const Text('Log out'),
          ),
          if (viewModel.logout.errorMessage case final message?) ...[
            const SizedBox(height: AppSizes.space2),
            Text(message, style: AppText.error),
          ],
        ],
      ),
    ),
  );
}
