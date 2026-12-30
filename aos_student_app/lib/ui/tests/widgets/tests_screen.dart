// AOS26: the Tests tab: tests to take and finished ones (T-1), or none yet
// (T-2).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/section_title.dart';
import '../view_models/tests_viewmodel.dart';
import 'test_cards.dart';
import 'tests_view.dart';

class TestsScreen extends StatelessWidget {
  const TestsScreen({super.key, required this.viewModel, required this.icons});

  final TestsViewModel viewModel;

  /// The bell and the Profile icon.
  final Widget icons;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tests'), actions: [icons]),
    body: TestsView(viewModel: viewModel, builder: _page),
  );

  List<Widget> _page(StudentTests tests) {
    final StudentTests(:toTake, :finished) = tests;
    return [
      if (toTake.isEmpty && finished.isEmpty)
        const EmptyState(
          icon: Icons.assignment_outlined,
          title: 'No tests yet',
          body: "Your academy sends tests here. You'll get a message when one is ready.",
        ),
      if (toTake.isNotEmpty) const SectionTitle('Tests to do', first: true),
      for (final (i, test) in toTake.indexed) ...[
        TestToTakeCard(test, viewModel: viewModel, first: i == 0),
        const SizedBox(height: AppSizes.space3),
      ],
      if (finished.isNotEmpty) ...[
        SectionTitle('Finished', first: toTake.isEmpty),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, test) in finished.indexed) ...[
                if (i > 0)
                  const Divider(height: 1, indent: AppSizes.space4, endIndent: AppSizes.space4),
                FinishedTestRow(test),
              ],
            ],
          ),
        ),
      ],
    ];
  }
}
