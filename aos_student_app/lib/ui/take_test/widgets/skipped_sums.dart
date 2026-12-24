// AOS26: the way back to Skipped sums (SD-15): their numbers as big buttons, in
// a panel over the open sum (S-3, S-7) and on the last page (S-8).

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';
import '../../core/ui/bottom_panel.dart';
import '../../core/ui/time_left.dart';
import '../view_models/take_test_viewmodel.dart';

/// Where leaving a Skipped sum goes: a sum, or the last page.
String backToWords(int? number) => number == null ? 'Go back' : 'Back to sum $number';

class SkippedPanel extends StatelessWidget {
  const SkippedPanel({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    void close() => viewModel.showSkipped(false);
    return BottomPanel(
      onClose: close,
      title: Row(
        children: [
          const Expanded(child: Text('Skipped sums', style: AppText.title)),
          TimeLeft(viewModel.secondsLeft),
        ],
      ),
      body: [
        const Text('Press a number to answer it.', style: AppText.secondary),
        const SizedBox(height: AppSizes.space3),
        SkippedNumbers(viewModel.sitting.skippedNumbers, onOpen: viewModel.openSkipped),
      ],
      buttons: [
        OutlinedButton(
          key: const Key('close-skipped'),
          onPressed: close,
          child: Text(backToWords(viewModel.sitting.questionNumber)),
        ),
      ],
    );
  }
}

/// The numbers as big buttons, four in a row.
class SkippedNumbers extends StatelessWidget {
  const SkippedNumbers(this.numbers, {super.key, required this.onOpen});

  final List<int> numbers;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSizes.space2,
      runSpacing: AppSizes.space2,
      children: [
        for (final number in numbers)
          SizedBox(
            width: (box.maxWidth - 3 * AppSizes.space2) / 4,
            height: 64,
            child: OutlinedButton(
              key: Key('skipped-$number'),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.bgBrandMuted,
                foregroundColor: AppColors.textBrandStrong,
                side: const BorderSide(color: AppColors.bgBrand),
                padding: EdgeInsets.zero,
                textStyle: AppText.title,
              ),
              onPressed: () => onOpen(number),
              child: FittedBox(child: Text('$number', semanticsLabel: 'Sum $number')),
            ),
          ),
      ],
    ),
  );
}
