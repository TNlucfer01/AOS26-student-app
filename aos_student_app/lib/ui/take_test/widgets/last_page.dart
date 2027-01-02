// AOS26: every sum is done (T-9): hand in while the timer still runs. With
// Skipped sums (S-8) their numbers come first, and Submit asks (SD-27).

import 'package:material_ui/material_ui.dart';

import '../../core/command_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/circle_icon.dart';
import '../../core/ui/command_button.dart';
import '../../core/ui/time_left.dart';
import '../view_models/take_test_viewmodel.dart';
import 'leave_button.dart';
import 'no_internet_note.dart';
import 'outcome_page.dart';
import 'skipped_sums.dart';

class LastPage extends StatelessWidget {
  const LastPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final skipped = viewModel.sitting.skippedNumbers;
    return OutcomePage(
      top: LeaveButton(viewModel: viewModel),
      error: viewModel.handIn.errorMessage,
      button: CommandButton(
        buttonKey: const Key('hand-in'),
        label: 'Submit',
        busy: viewModel.handIn.running,
        onPressed: skipped.isEmpty ? viewModel.handIn.execute : () => viewModel.askToHandIn(true),
        settles: true,
      ),
      icon: skipped.isEmpty
          ? const CircleIcon(
              Icons.check,
              background: AppColors.bgSuccessMuted,
              colour: AppColors.textSuccess,
            )
          : null,
      headline: skipped.isEmpty
          ? 'You reached the last sum'
          : 'You skipped ${sumsWords(skipped.length)}',
      more: [
        if (skipped.isNotEmpty) ...[
          Text(
            skipped.length == 1 ? 'Press the number to answer it' : 'Press a number to answer it',
            style: AppText.label,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.space3),
          SkippedNumbers(skipped, onOpen: viewModel.openSkipped),
          const SizedBox(height: AppSizes.space6),
        ],
        Text(
          skipped.isEmpty
              ? 'All ${viewModel.sitting.questionCount} answered'
              : '${viewModel.sitting.answeredCount} answered · ${skipped.length} skipped',
          style: AppText.heading.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSizes.space3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: TimeLeft(viewModel.secondsLeft, words: ' left'),
        ),
        const SizedBox(height: AppSizes.space6),
        if (viewModel.noInternet) ...[
          NoInternetNote(viewModel.rules.noInternet),
          const SizedBox(height: AppSizes.space4),
        ],
        // With Skipped sums the panel says it.
        if (skipped.isEmpty)
          const Text(
            "You can't change answers after you submit.",
            style: AppText.secondary,
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
