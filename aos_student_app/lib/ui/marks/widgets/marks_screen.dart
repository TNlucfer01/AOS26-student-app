// AOS26: the marks of a finished test, opened from Home or the Tests tab
// (T-13).

import 'package:material_ui/material_ui.dart';

import '../../../utils/dates.dart';
import '../../core/ui/loaded_view.dart';
import '../../core/ui/old_note.dart';
import '../view_models/marks_viewmodel.dart';
import 'marks_page.dart';

class MarksScreen extends StatelessWidget {
  const MarksScreen({super.key, required this.viewModel});

  final MarksViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => switch (viewModel.value?.marks) {
      final marks? => MarksPage(
        testId: viewModel.testId,
        marks: marks,
        headline: 'Taken ${formatDayMonth(marks.takenAt)}',
        note: OldNote(viewModel),
        onRefresh: viewModel.load.execute,
      ),
      null => Scaffold(
        appBar: AppBar(title: Text(viewModel.name)),
        body: LoadedView(
          viewModel: viewModel,
          safe: 'Your marks are safe.',
          builder: (_) => const [],
        ),
      ),
    },
  );
}
