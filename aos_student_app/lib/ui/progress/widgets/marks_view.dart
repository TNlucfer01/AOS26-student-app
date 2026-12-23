// AOS26: all marks: how many tests, the average, the best, and every test
// (P-2).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_progress.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/title_row.dart';

class MarksView extends StatelessWidget {
  const MarksView(this.progress, {super.key});

  final TestProgress progress;

  @override
  Widget build(BuildContext context) {
    final TestProgress(:taken, :averagePercent, :best) = progress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Three in a row: letters bigger than this don't fit anyway.
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Row(
            spacing: AppSizes.space2,
            children: [
              _Fact('${taken.length}', taken.length == 1 ? 'test' : 'tests'),
              if (averagePercent != null) _Fact('$averagePercent%', 'average'),
              if (best != null) _Fact('${best.score}/${best.outOf}', 'best'),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.space3),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, test) in taken.indexed) ...[
                if (i > 0)
                  const Divider(height: 1, indent: AppSizes.space4, endIndent: AppSizes.space4),
                _MarksRow(test),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.value, this.words);

  final String value;
  final String words;

  @override
  Widget build(BuildContext context) => Expanded(
    child: MergeSemantics(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.space3, horizontal: AppSizes.space1),
        child: Column(
          children: [
            FittedBox(
              child: Text(value, style: AppText.title.copyWith(color: AppColors.textBrand)),
            ),
            FittedBox(child: Text(words, style: AppText.secondary)),
          ],
        ),
      ),
    ),
  );
}

class _MarksRow extends StatelessWidget {
  const _MarksRow(this.test);

  final FinishedTest test;

  @override
  Widget build(BuildContext context) {
    final FinishedTest(:endedAt, :levelName, :timeTakenSeconds, :percent) = test;
    return InkWell(
      key: Key('progress-test-${test.id}'),
      onTap: () => Navigator.pushNamed(context, Routes.marks(test.id)),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.space4),
        child: TitleRow(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(test.name, style: AppText.label),
              const SizedBox(height: AppSizes.space1),
              Text(
                [
                  if (endedAt != null) formatDayMonth(endedAt),
                  ?levelName,
                  if (timeTakenSeconds != null) formatMinutesSeconds(timeTakenSeconds),
                ].join(' · '),
                style: AppText.secondary,
              ),
            ],
          ),
          end: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${test.score ?? 0}/${test.outOf ?? 0}',
                semanticsLabel: '${test.score ?? 0} out of ${test.outOf ?? 0}',
                style: AppText.stat.copyWith(color: AppColors.textBrand),
              ),
              if (percent != null) Text('$percent%', style: AppText.secondary),
            ],
          ),
        ),
      ),
    );
  }
}
