// AOS26: every sum is done (T-9): hand in while the timer still runs.

import 'package:material_ui/material_ui.dart';

import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/busy_label.dart';
import '../../core/ui/time_left.dart';
import '../view_models/take_test_viewmodel.dart';
import 'no_internet_note.dart';
import '../../core/ui/page_with_button.dart';
import 'skipped_sums.dart';

class LastPage extends StatelessWidget {
  const LastPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final skipped = viewModel.sitting.skippedNumbers;
    return PageWithButton(
      centered: true,
      error: viewModel.handIn.errorMessage,
      button: FilledButton(
        key: const Key('hand-in'),
        onPressed: viewModel.handIn.running ? null : viewModel.handIn.execute,
        child: BusyLabel(busy: viewModel.handIn.running, label: 'Hand in'),
      ),
      children: [
        const CircleIcon(
          Icons.check,
          background: AppColors.bgSuccessMuted,
          colour: AppColors.textSuccess,
        ),
        const SizedBox(height: AppSizes.space4),
        const Text('That was the last one', style: AppText.title, textAlign: TextAlign.center),
        const SizedBox(height: AppSizes.space3),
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
        if (skipped.isNotEmpty) ...[
          Text(
            skipped.length == 1
                ? 'Press the number to answer the skipped sum'
                : 'Press a number to answer a skipped sum',
            style: AppText.label,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSizes.space3),
          SkippedNumbers(skipped, onOpen: viewModel.openSkipped),
          const SizedBox(height: AppSizes.space4),
        ],
        if (viewModel.noInternet) ...[
          NoInternetNote(viewModel.rules.noInternet),
          const SizedBox(height: AppSizes.space4),
        ],
        const Text(
          "You can't change answers after you hand in.",
          style: AppText.secondary,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
