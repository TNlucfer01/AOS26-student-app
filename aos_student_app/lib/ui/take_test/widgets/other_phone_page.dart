// AOS26: the test was opened on another phone, which holds it now (SD-11). No
// screen is drawn for this; it follows Time's up (T-10).

import 'package:material_ui/material_ui.dart';

import '../../core/command_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/circle_icon.dart';
import '../../core/ui/command_button.dart';
import '../view_models/take_test_viewmodel.dart';
import 'outcome_page.dart';

class OtherPhonePage extends StatelessWidget {
  const OtherPhonePage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) => OutcomePage(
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
        CommandButton(
          buttonKey: const Key('continue-here'),
          label: 'Continue here',
          busy: viewModel.start.running,
          onPressed: viewModel.start.execute,
          outlined: true,
          settles: true,
        ),
      ],
    ),
    icon: const CircleIcon(
      Icons.smartphone,
      background: AppColors.bgAccentMuted,
      colour: AppColors.textAccentStrong,
    ),
    headline: 'This ${viewModel.rules.noun} was opened on another phone',
    words: viewModel.lostAnswers
        ? 'Answers not sent from this phone are lost. The others are saved.'
        : 'Your answers are saved.',
  );
}
