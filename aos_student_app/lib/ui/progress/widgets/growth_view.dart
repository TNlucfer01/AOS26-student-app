// AOS26: how this month goes (P-5), then how the last 6 tests went: right
// answers, time taken and the time for each sum (P-1).

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/month_report.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_progress.dart';
import '../../../utils/dates.dart';
import '../../../utils/percent.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import 'line_graph.dart';
import 'month_card.dart';

class GrowthView extends StatelessWidget {
  const GrowthView(this.progress, {super.key, required this.month});

  final TestProgress progress;

  /// Null while there is none to show.
  final MonthReport? month;

  @override
  Widget build(BuildContext context) {
    final last = progress.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (month case final month? when month.hasTests) ...[
          MonthCard(month),
          const SizedBox(height: AppSizes.space3),
        ],
        _GraphCard(
          title: 'Right answers',
          points: [
            for (final t in last)
              if (t.accuracyPercent case final percent?) (t, percent),
          ],
          colour: AppColors.textBrand,
          words: formatPercent,
          axisWords: (percent) => '$percent%',
          // Doesn't start at 0, so small steps stay visible.
          axis: (low, _) => (min(low ~/ 20 * 20, 80), 100),
        ),
        const SizedBox(height: AppSizes.space3),
        _GraphCard(
          title: 'Time taken',
          points: [
            for (final t in last)
              if (t.timeTakenSeconds case final seconds?) (t, seconds),
          ],
          colour: AppColors.textAccentStrong,
          words: formatDuration,
          axisWords: (seconds) => '${seconds ~/ 60} min',
          // An even number of minutes, so the line in the middle is a whole one.
          axis: (low, high) {
            final (bottom, top) = (low ~/ 60, high ~/ 60 + 1);
            return (bottom * 60, (top + (top - bottom) % 2) * 60);
          },
        ),
        const SizedBox(height: AppSizes.space3),
        // Tests differ in length, so this says better if the student got faster.
        _GraphCard(
          title: 'Time for each sum',
          points: [
            for (final t in last)
              if (t.tenthsPerSum case final tenths?) (t, tenths),
          ],
          colour: AppColors.textSuccess,
          words: (tenths) => '${tenths ~/ 10}.${tenths % 10} sec',
          axisWords: (tenths) => '${tenths ~/ 10}.${tenths % 10}',
          axis: (low, high) => (low ~/ 20 * 20, (high ~/ 20 + 1) * 20),
          more: 'slower than',
          less: 'faster than',
        ),
        const SizedBox(height: AppSizes.space4),
        Text(
          last.length == 1
              ? 'The graph grows with your next tests.'
              : 'The last ${last.length} tests, ${last.first.name} to ${last.last.name}',
          style: AppText.secondary,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _GraphCard<T extends num> extends StatelessWidget {
  const _GraphCard({
    required this.title,
    required this.points,
    required this.colour,
    required this.words,
    required this.axisWords,
    required this.axis,
    this.more = 'up from',
    this.less = 'down from',
  });

  final String title;

  /// Oldest first.
  final List<(FinishedTest, T)> points;
  final Color colour;
  final String Function(T value) words;

  /// Shorter, for the grid lines.
  final String Function(int value) axisWords;

  /// The bottom and top of the graph for the lowest and highest value.
  final (int, int) Function(T low, T high) axis;

  /// Before the first value, when the last one is higher or lower.
  final String more;
  final String less;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink(); // old tests didn't keep it
    final (firstTest, first) = points.first;
    final (lastTest, last) = points.last;
    final values = [for (final (_, value) in points) value];
    final (bottom, top) = axis(values.reduce(min<T>), values.reduce(max<T>));
    final change = last > first
        ? ', $more ${words(first)}'
        : last < first
        ? ', $less ${words(first)}'
        : ', the same as in ${firstTest.name}';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppText.secondary.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSizes.space1),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSizes.space2,
            children: [
              Text(words(last), style: AppText.title),
              Text(
                'in ${lastTest.name}${points.length == 1 ? '' : change}',
                style: AppText.secondary,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.space3),
          Semantics(
            label: 'Graph: ${[for (final (t, v) in points) '${t.name} ${words(v)}'].join(', ')}',
            child: ExcludeSemantics(
              child: LineGraph(
                values: values,
                bottom: bottom,
                top: top,
                words: axisWords,
                colour: colour,
                from: _day(firstTest),
                to: points.length == 1 ? '' : _day(lastTest),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _day(FinishedTest test) =>
      test.endedAt == null ? '' : formatDayMonth(test.endedAt!);
}
