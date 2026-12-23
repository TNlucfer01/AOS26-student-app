// AOS26: the marks, right after handing in (T-11). No rank (SD-9). "See every
// question" joins with ticket #12.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/test_marks.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../view_models/take_test_viewmodel.dart';
import 'take_test_screen.dart';

class MarksPage extends StatelessWidget {
  const MarksPage({super.key, required this.viewModel});

  final TakeTestViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final TestMarks(:name, :score, :outOf, :wrong, :skipped, :accuracyPercent, :timeTakenSeconds) =
        viewModel.marks!;
    return PageWithButton(
      title: name,
      button: FilledButton(
        key: const Key('marks-done'),
        onPressed: () => Navigator.pop(context),
        child: const Text('Done'),
      ),
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSizes.space5),
          child: Column(
            children: [
              Text(
                'You finished, ${viewModel.studentName}!',
                style: AppText.heading.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.space2),
              Text(
                '$score/$outOf',
                semanticsLabel: '$score out of $outOf',
                style: AppText.sumLine.copyWith(color: AppColors.textBrand),
              ),
              const SizedBox(height: AppSizes.space2),
              Text(
                // floor: 99.6 must not read as all right.
                '${accuracyPercent.floor()}% right · ${formatMinutesSeconds(timeTakenSeconds)} taken',
                style: AppText.heading,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.space4),
        AppCard(
          padding: const EdgeInsets.symmetric(
            vertical: AppSizes.space4,
            horizontal: AppSizes.space2,
          ),
          child: Row(
            children: [
              _Count(Icons.check, AppColors.textSuccess, score, 'right'),
              _Count(Icons.close, AppColors.textDanger, wrong, 'wrong'),
              _Count(Icons.remove, AppColors.textSecondary, skipped, 'skipped'),
            ],
          ),
        ),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.icon, this.colour, this.count, this.words);

  final IconData icon;
  final Color colour;
  final int count;
  final String words;

  @override
  Widget build(BuildContext context) => Expanded(
    child: MergeSemantics(
      child: Column(
        key: Key('count-$words'),
        children: [
          Icon(icon, color: colour),
          const SizedBox(height: AppSizes.space1),
          Text('$count', style: AppText.title),
          Text(words, style: AppText.secondary),
        ],
      ),
    ),
  );
}
