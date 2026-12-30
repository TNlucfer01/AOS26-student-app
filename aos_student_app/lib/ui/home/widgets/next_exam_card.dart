// AOS26: the first exam still to come, on Home (H-8), so nobody forgets the day.
// Pressing it opens the exam's times and rules.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_competition.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';

class NextExamCard extends StatelessWidget {
  const NextExamCard(this.exam, {super.key});

  final StudentCompetition exam;

  @override
  Widget build(BuildContext context) {
    final StudentCompetition(:id, :name, :opensAt, :closesAt) = exam;
    return AppCard(
      key: const Key('next-exam'),
      onTap: () => Navigator.pushNamed(context, Routes.competition(id)),
      child: Row(
        children: [
          const Icon(Icons.event_outlined, color: AppColors.textBrand),
          const SizedBox(width: AppSizes.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$name ${_when(opensAt)}', style: AppText.label),
                const SizedBox(height: AppSizes.space1),
                Text(
                  '${formatLongDay(opensAt)}, ${formatSlot(opensAt, closesAt)}',
                  style: AppText.secondary,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  static String _when(DateTime opensAt) => switch (daysFromToday(opensAt)) {
    <= 0 => 'is today',
    1 => 'is tomorrow',
    final days => 'in $days days',
  };
}
