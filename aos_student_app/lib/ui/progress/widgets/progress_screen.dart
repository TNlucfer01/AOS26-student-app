// AOS26: the Progress tab: Growth (P-1), Marks (P-2) and Levels (P-3). Before
// the first test, Growth and Marks have nothing yet (P-4).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_progress.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/empty_state.dart';
import '../../tests/widgets/tests_view.dart';
import '../view_models/progress_viewmodel.dart';
import 'growth_view.dart';
import 'levels_view.dart';
import 'marks_view.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.viewModel, required this.icons});

  final ProgressViewModel viewModel;

  /// The bell and the Profile icon.
  final Widget icons;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Progress'), actions: [icons]),
    body: TestsView(
      viewModel: viewModel,
      header: () => _Parts(viewModel),
      builder: (tests) => [_page(tests)],
    ),
  );

  Widget _page(StudentTests tests) {
    final progress = TestProgress(tests);
    return switch (viewModel.part) {
      ProgressPart.levels => LevelsView(tests.levels),
      _ when progress.taken.isEmpty => const EmptyState(
        icon: Icons.show_chart,
        title: 'Nothing to show yet',
        body: 'Your graph starts after your first test.',
      ),
      ProgressPart.growth => GrowthView(progress, month: viewModel.month),
      ProgressPart.marks => MarksView(progress),
    };
  }
}

/// Growth, Marks or Levels.
class _Parts extends StatelessWidget {
  const _Parts(this.viewModel);

  final ProgressViewModel viewModel;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    // Three in a row: bigger letters don't fit anyway.
    maxScaleFactor: 1.3,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.space4, vertical: AppSizes.space2),
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: Row(
        spacing: AppSizes.space2,
        children: [
          for (final part in ProgressPart.values)
            Expanded(
              child: MergeSemantics(
                child: Semantics(
                  selected: viewModel.part == part,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: AppSizes.space2),
                      textStyle: AppText.label,
                      backgroundColor: viewModel.part == part ? AppColors.bgBrandMuted : null,
                      foregroundColor: viewModel.part == part
                          ? AppColors.textBrandStrong
                          : AppColors.textSecondary,
                    ),
                    onPressed: () => viewModel.show(part),
                    child: FittedBox(child: Text(part.label)),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
