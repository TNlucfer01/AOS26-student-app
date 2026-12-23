// AOS26: a running test is on its way from the server (Continue on H-2). Without
// internet the button tries again.

import 'package:material_ui/material_ui.dart';

import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/busy_label.dart';
import '../view_models/take_test_viewmodel.dart';
import '../../core/ui/page_with_button.dart';

class ContinuePage extends StatelessWidget {
  const ContinuePage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) => PageWithButton(
    title: viewModel.title,
    centered: true,
    error: viewModel.start.errorMessage,
    button: FilledButton(
      key: const Key('continue'),
      onPressed: viewModel.start.running ? null : viewModel.start.execute,
      child: BusyLabel(
        busy: viewModel.start.running,
        label: viewModel.isExam ? 'Open exam' : 'Continue test',
      ),
    ),
    children: [
      Text(
        viewModel.isExam
            ? 'Stay online. Only answers that reach us before the time ends count.'
            : 'Your answers are saved. The timer keeps running.',
        style: AppText.body,
        textAlign: TextAlign.center,
      ),
    ],
  );
}
