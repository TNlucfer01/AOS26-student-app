// AOS26: "This month" at the top of Growth (P-5): what a parent wants to know,
// in words instead of a graph.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/month_report.dart';
import '../../../utils/percent.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/fact_row.dart';

class MonthCard extends StatelessWidget {
  const MonthCard(this.month, {super.key});

  final MonthReport month;

  @override
  Widget build(BuildContext context) {
    final MonthReport(:taken, :missed, :averagePercent) = month;
    return AppCard(
      key: const Key('this-month'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: const Text('This month', style: AppText.heading)),
          Text(month.name, style: AppText.secondary),
          FactRow(
            Icons.assignment_turned_in_outlined,
            '$taken ${taken == 1 ? 'test' : 'tests'} taken',
            missed == 0 ? 'None missed' : '$missed missed',
          ),
          if (averagePercent != null)
            FactRow(
              Icons.show_chart,
              '${formatPercent(averagePercent)} average',
              _change(averagePercent),
            ),
          if (month.strongest case final type?)
            FactRow(
              Icons.thumb_up_outlined,
              'Strongest: ${type.words}',
              '${formatPercent(type.percent)} right',
            ),
          if (month.weakest case final type?)
            FactRow(
              Icons.edit_outlined,
              'To practise: ${type.words}',
              '${formatPercent(type.percent)} right',
            ),
          if (month.newLevelName case final level?)
            FactRow(Icons.stairs_outlined, 'Moved up to $level', 'Well done!'),
          if (month.bestYet case final best?)
            FactRow(
              Icons.star_outline,
              'Best marks yet',
              '${formatPercent(best.percent)} in ${best.testName}',
            ),
        ],
      ),
    );
  }

  String _change(double average) => switch (month.lastMonthPercent) {
    null => 'No tests the month before',
    final before when average > before => 'Up from ${formatPercent(before)} last month',
    final before when average < before => 'Down from ${formatPercent(before)} last month',
    _ => 'The same as last month',
  };
}
