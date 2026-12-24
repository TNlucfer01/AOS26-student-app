// AOS26: a running test is on its way from the server (Continue on H-2). Without
// internet the button tries again.

import 'package:material_ui/material_ui.dart';

import '../../core/command_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/command_button.dart';
import '../../core/ui/page_with_button.dart';
import '../view_models/take_test_viewmodel.dart';

class ContinuePage extends StatelessWidget {
  const ContinuePage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) => PageWithButton(
    title: viewModel.title,
    centered: true,
    error: viewModel.start.errorMessage,
    button: CommandButton(
      buttonKey: const Key('continue'),
      label: viewModel.rules.openButton,
      busy: viewModel.start.running,
      onPressed: viewModel.start.execute,
    ),
    children: [Text(viewModel.rules.openWords, style: AppText.body, textAlign: TextAlign.center)],
  );
}
