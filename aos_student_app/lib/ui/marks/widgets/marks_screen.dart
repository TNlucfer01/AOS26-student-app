// AOS26: the marks of a finished test, opened from Home or the Tests tab
// (T-13).

import 'package:material_ui/material_ui.dart';

import '../../../utils/dates.dart';
import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/load_view.dart';
import '../view_models/marks_viewmodel.dart';
import 'marks_page.dart';

class MarksScreen extends StatelessWidget {
  const MarksScreen({super.key, required this.viewModel});

  final MarksViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewModel, viewModel.load]),
    builder: (context, _) {
      if (viewModel.review?.marks case final marks?) {
        return MarksPage(
          testId: viewModel.testId,
          marks: marks,
          headline: 'Taken ${formatDayMonth(marks.takenAt)}',
        );
      }
      return Scaffold(
        appBar: AppBar(title: Text(viewModel.name)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.space4),
          child: LoadView(
            loading: viewModel.load.running,
            offline: viewModel.load.offline,
            onRetry: viewModel.load.execute,
          ),
        ),
      );
    },
  );
}
