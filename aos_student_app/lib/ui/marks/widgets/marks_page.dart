// AOS26: a test's marks, right after handing in (T-11) and later (T-13). No
// rank (SD-9).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/test_marks.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../../utils/percent.dart';
import '../../../utils/score.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/page_with_button.dart';

class MarksPage extends StatelessWidget {
  const MarksPage({
    super.key,
    required this.testId,
    required this.marks,
    required this.headline,
    this.note,
    this.onRefresh,
  });

  final int testId;
  final TestMarks marks;

  /// Above the marks, such as "You finished, Anu!".
  final String headline;

  /// Above everything, when the marks may be old.
  final Widget? note;

  /// Pulling down loads them again.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final TestMarks(:name, :score, :outOf, :wrong, :skipped, :accuracyPercent, :timeTakenSeconds) =
        marks;
    return PageWithButton(
      title: name,
      onRefresh: onRefresh,
      button: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            key: const Key('every-question'),
            style: AppTheme.softButton,
            onPressed: () => Navigator.pushNamed(context, Routes.everyQuestion(testId)),
            child: const Text('See every sum'),
          ),
          const SizedBox(height: AppSizes.space2),
          FilledButton(
            key: const Key('marks-done'),
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
      children: [
        ?note,
        AppCard(
          padding: const EdgeInsets.all(AppSizes.space5),
          child: Column(
            children: [
              Text(
                headline,
                style: AppText.heading.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.space2),
              Text(
                formatScore(score, outOf),
                semanticsLabel: sayScore(score, outOf),
                style: AppText.huge.copyWith(color: AppColors.textBrand),
              ),
              const SizedBox(height: AppSizes.space2),
              Text(
                '${formatPercent(accuracyPercent)} right · took ${formatDuration(timeTakenSeconds)}',
                semanticsLabel:
                    '${formatPercent(accuracyPercent)} right, took ${sayMinutesSeconds(timeTakenSeconds)}',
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
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(words, style: AppText.secondary),
          ),
        ],
      ),
    ),
  );
}
