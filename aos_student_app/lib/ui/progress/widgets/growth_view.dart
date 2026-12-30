// AOS26: how the last 6 tests went: right answers and time taken (P-1).

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_progress.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import 'line_graph.dart';

class GrowthView extends StatelessWidget {
  const GrowthView(this.progress, {super.key});

  final TestProgress progress;

  @override
  Widget build(BuildContext context) {
    final last = progress.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _GraphCard(
          title: 'Right answers',
          points: [
            for (final t in last)
              if (t.accuracyPercent case final percent?) (t, percent),
          ],
          colour: AppColors.textBrand,
          words: (percent) => '$percent%',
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
          axisWords: formatMinutesSeconds,
          axis: (low, high) => (low ~/ 60 * 60, (high ~/ 60 + 1) * 60),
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

class _GraphCard extends StatelessWidget {
  const _GraphCard({
    required this.title,
    required this.points,
    required this.colour,
    required this.words,
    required this.axisWords,
    required this.axis,
  });

  final String title;

  /// Oldest first.
  final List<(FinishedTest, int)> points;
  final Color colour;
  final String Function(int value) words;

  /// Shorter, for the grid lines.
  final String Function(int value) axisWords;

  /// The bottom and top of the graph for the lowest and highest value.
  final (int, int) Function(int low, int high) axis;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) return const SizedBox.shrink(); // old tests didn't keep it
    final (firstTest, first) = points.first;
    final (lastTest, last) = points.last;
    final values = [for (final (_, value) in points) value];
    final (bottom, top) = axis(values.reduce(min), values.reduce(max));
    final change = last > first
        ? ', up from ${words(first)}'
        : last < first
        ? ', down from ${words(first)}'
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
