// AOS26: the way back to Skipped sums (SD-15): their numbers as big buttons, in
// a panel over the open sum (S-3, S-7) and on the last page (S-8).

import 'package:material_ui/material_ui.dart';

import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../view_models/take_test_viewmodel.dart';

/// Where leaving a Skipped sum goes: a sum, or the last page.
String backToWords(int? number) => number == null ? 'Go back' : 'Back to sum $number';

/// Part of the page, not a separate sheet, so its timer runs on and it closes
/// with the page when the time is up.
class SkippedPanel extends StatelessWidget {
  const SkippedPanel({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    void close() => viewModel.showSkipped(false);
    return BlockSemantics(
      child: Stack(
        children: [
          ModalBarrier(color: AppColors.bgNavy.withValues(alpha: 0.55), onDismiss: close),
          Align(
            alignment: Alignment.bottomCenter,
            child: Material(
              color: AppColors.bgSurface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLarge)),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.space4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Expanded(child: Text('Skipped sums', style: AppText.title)),
                          Text(
                            formatMinutesSeconds(viewModel.secondsLeft),
                            style: AppText.heading.copyWith(color: AppColors.textBrandStrong),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.space2),
                      const Text('Press a number to answer it.', style: AppText.secondary),
                      const SizedBox(height: AppSizes.space3),
                      Flexible(
                        child: SingleChildScrollView(
                          child: SkippedNumbers(
                            viewModel.skippedNumbers,
                            onOpen: viewModel.openSkipped,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.space3),
                      OutlinedButton(
                        key: const Key('close-skipped'),
                        onPressed: close,
                        child: Text('Back to sum ${viewModel.questionNumber}'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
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
