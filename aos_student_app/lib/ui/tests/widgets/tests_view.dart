// AOS26: the scrolling page Home, Tests and Progress share: the loaded tests
// with what the family must know first.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/callout.dart';
import '../../core/ui/limited_note.dart';
import '../../core/ui/loaded_view.dart';
import '../view_models/tests_viewmodel.dart';

class TestsView extends StatelessWidget {
  const TestsView({super.key, required this.viewModel, required this.builder, this.header});

  final TestsViewModel viewModel;
  final List<Widget> Function(StudentTests tests) builder;

  /// Scrolls with the page, edge to edge.
  final Widget Function()? header;

  @override
  Widget build(BuildContext context) => LoadedView(
    viewModel: viewModel,
    header: header,
    safe: 'Your marks are safe.',
    builder: (tests) => [
      if (viewModel.limited case final words?) LimitedNote(words),
      // The test went on on another phone (SD-11).
      for (final name in viewModel.lostAnswersIn)
        _lost(
          Icons.smartphone,
          '$name was opened on another phone. Answers not sent from this phone are lost.',
        ),
      for (final late in viewModel.lateAnswersIn)
        _lost(Icons.schedule, '${late.name}: ${late.words}'),
      ...builder(tests),
    ],
  );

  Widget _lost(IconData icon, String words) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.space4),
    child: Semantics(
      liveRegion: true,
      child: Callout(icon: icon, child: Text(words)),
    ),
  );
}
