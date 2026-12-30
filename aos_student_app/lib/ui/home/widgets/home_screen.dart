// AOS26: Home (H-1, H-3 to H-8): who is logged in and their Level, the exam that
// is open, the test to take first, the next exam, and the last result.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/level_rod.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/section_title.dart';
import '../../tests/widgets/test_cards.dart';
import '../../tests/widgets/tests_view.dart';
import '../view_models/home_viewmodel.dart';
import 'exam_card.dart';
import 'new_version_callout.dart';
import 'next_exam_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.viewModel, required this.icons});

  final HomeViewModel viewModel;

  /// The bell and the Profile icon.
  final Widget icons;

  @override
  Widget build(BuildContext context) => Scaffold(
    // No bar of its own: this only colours the phone's status bar.
    appBar: AppBar(toolbarHeight: 0),
    body: TestsView(
      viewModel: viewModel,
      header: () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(viewModel: viewModel, icons: icons),
          NewVersionCallout(viewModel: viewModel),
        ],
      ),
      builder: _page,
    ),
  );

  List<Widget> _page(StudentTests tests) {
    final next = tests.toTake.firstOrNull;
    final last = tests.lastResult;
    final exams = viewModel.openExams;
    return [
      for (final exam in exams) ExamCard(exam),
      if (next != null)
        TestToTakeCard(next, viewModel: viewModel, first: exams.isEmpty)
      else if (exams.isEmpty)
        const EmptyState(
          icon: Icons.assignment_outlined,
          title: 'No tests right now',
          body: 'When your academy sends a test, it shows here.',
        ),
      if (viewModel.nextExam case final exam?) ...[
        const SectionTitle('Next exam'),
        NextExamCard(exam),
      ],
      if (last != null) ...[
        const SectionTitle('Last result'),
        AppCard(padding: EdgeInsets.zero, child: FinishedTestRow(last)),
      ],
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.viewModel, required this.icons});

  final HomeViewModel viewModel;
  final Widget icons;

  @override
  Widget build(BuildContext context) {
    final student = viewModel.student;
    return Container(
      color: AppColors.bgBrand,
      padding: const EdgeInsets.all(AppSizes.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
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
                  ],
                ),
              ),
              icons,
            ],
          ),
          const SizedBox(height: AppSizes.space4),
          Text(student.levelName, style: AppText.heading.copyWith(color: AppColors.textOnBrand)),
          const SizedBox(height: AppSizes.space2),
          LevelRod(level: student.level, onBrand: true),
        ],
      ),
    );
  }
}
