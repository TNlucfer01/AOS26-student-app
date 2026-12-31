// AOS26: all marks: how many tests, the average, the best, and every test
// (P-2).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/test_progress.dart';
import '../../../utils/percent.dart';
import '../../../utils/score.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../tests/widgets/test_cards.dart';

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
              if (averagePercent != null) _Fact(formatPercent(averagePercent), 'average'),
              if (best != null)
                _Fact(
                  formatScore(best.score!, best.outOf!),
                  'best',
                  spoken: sayScore(best.score!, best.outOf!),
                ),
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
                FinishedTestRow(test, inMarks: true),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.value, this.words, {this.spoken});

  final String value;
  final String words;

  /// How a screen reader says [value], when that is different.
  final String? spoken;

  @override
  Widget build(BuildContext context) => Expanded(
    child: MergeSemantics(
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.space3, horizontal: AppSizes.space1),
        child: Column(
          children: [
            FittedBox(
              child: Text(
                value,
                semanticsLabel: spoken,
                style: AppText.title.copyWith(color: AppColors.textBrand),
              ),
            ),
            FittedBox(child: Text(words, style: AppText.secondary)),
          ],
        ),
      ),
    ),
  );
}
