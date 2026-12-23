// AOS26: one Competition on the tab: its day, the Slot and where it is (C-1).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_competition.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/pill.dart';

class CompetitionCard extends StatelessWidget {
  const CompetitionCard(this.competition, {super.key});

  final StudentCompetition competition;

  @override
  Widget build(BuildContext context) {
    final StudentCompetition(:id, :name, :state, :opensAt, :closesAt) = competition;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.space3),
      child: AppCard(
        key: Key('competition-$id'),
        padding: const EdgeInsets.all(AppSizes.space3),
        onTap: () => Navigator.pushNamed(context, Routes.competition(id)),
        child: Row(
          children: [
            _Day(opensAt),
            const SizedBox(width: AppSizes.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppText.label),
                  const SizedBox(height: AppSizes.space1),
                  Text(switch (state) {
                    CompetitionState.coming ||
                    CompetitionState.open => 'Your slot: ${formatSlot(opensAt, closesAt)}',
                    CompetitionState.handedIn => 'Handed in',
                    CompetitionState.resultsOut => _result(competition) ?? 'Handed in',
                    CompetitionState.absent => 'You missed the slot',
                  }, style: AppText.secondary),
                  const SizedBox(height: AppSizes.space2),
                  switch (state) {
                    CompetitionState.coming => Pill(_inDays(opensAt), tone: PillTone.brand),
                    CompetitionState.open => const Pill('Open now', tone: PillTone.accent),
                    CompetitionState.handedIn => const Pill(
                      'Waiting for results',
                      tone: PillTone.accent,
                    ),
                    CompetitionState.resultsOut => const Pill(
                      'Results out',
                      tone: PillTone.success,
                    ),
                    CompetitionState.absent => const Pill('Absent'),
                  },
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  static String? _result(StudentCompetition competition) => switch (competition.result) {
    ExamResult(:final score, :final outOf, :final rankInLevel) =>
      '$score/$outOf · rank $rankInLevel in ${competition.levelName}',
    null => null,
  };

  static String _inDays(DateTime opensAt) => switch (daysUntil(opensAt, DateTime.now())) {
    <= 0 => 'Today',
    1 => 'Tomorrow',
    final days => 'In $days days',
  };
}

/// The exam day as a small calendar page.
class _Day extends StatelessWidget {
  const _Day(this.day);

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final [number, month] = formatDayMonth(day).split(' ');
    return Container(
      width: 48,
      height: 52,
      padding: const EdgeInsets.all(AppSizes.space1),
      decoration: BoxDecoration(
        color: AppColors.bgBrandSubtle,
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: MergeSemantics(
        child: FittedBox(
          child: Column(
            children: [
              Text(number, style: AppText.stat.copyWith(color: AppColors.textBrandStrong)),
              Text(
                month.toUpperCase(),
                semanticsLabel: month,
                style: AppText.caption.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
