// AOS26: the test was opened on another phone, which holds it now (SD-11). No
// screen is drawn for this; it follows Time's up (T-10).

import 'package:material_ui/material_ui.dart';

import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/busy_label.dart';
import '../view_models/take_test_viewmodel.dart';
import '../../core/ui/page_with_button.dart';

class OtherPhonePage extends StatelessWidget {
  const OtherPhonePage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) => PageWithButton(
    centered: true,
    error: viewModel.start.errorMessage,
    button: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          key: const Key('other-phone-done'),
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
        const SizedBox(height: AppSizes.space3),
        OutlinedButton(
          key: const Key('continue-here'),
          onPressed: viewModel.start.running ? null : viewModel.start.execute,
          child: BusyLabel(busy: viewModel.start.running, label: 'Continue here'),
        ),
      ],
    ),
    children: [
      const CircleIcon(
        Icons.smartphone,
        background: AppColors.bgAccentMuted,
        colour: AppColors.textAccentStrong,
      ),
      const SizedBox(height: AppSizes.space5),
      Semantics(
        liveRegion: true,
        child: Text(
          'Your ${viewModel.isExam ? 'exam' : 'test'} moved to another phone',
          style: AppText.title,
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: AppSizes.space3),
      Text(
        viewModel.lostAnswers
            ? "Answers that this phone hadn't sent are lost. The others are saved."
            : 'It was opened there last. Your answers are saved.',
        style: AppText.body.copyWith(color: AppColors.textSecondary),
        textAlign: TextAlign.center,
      ),
    ],
  );
}
