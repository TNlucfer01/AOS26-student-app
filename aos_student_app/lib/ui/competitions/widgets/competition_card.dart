// AOS26: one Competition on the tab: its day, the Slot and where it is (C-1).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_competition.dart';
import '../../../domain/models/what_now.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/pill.dart';

class CompetitionCard extends StatelessWidget {
  const CompetitionCard(this.competition, {super.key, required this.now});

  final StudentCompetition competition;
  final WhatNow now;

  @override
  Widget build(BuildContext context) {
    final StudentCompetition(:id, :name, :opensAt, :closesAt) = competition;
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
                  Text(switch (now) {
                    WhatNow.handInWaits => 'Handed in. It is sent when the internet is back.',
                    WhatNow.handedIn => 'Handed in',
                    WhatNow.resultsOut => _result(competition) ?? 'Handed in',
                    WhatNow.missed => 'You missed the slot',
                    _ => 'Your slot: ${formatSlot(opensAt, closesAt)}',
                  }, style: AppText.secondary),
                  const SizedBox(height: AppSizes.space2),
                  switch (now) {
                    WhatNow.notYet => Pill(_inDays(opensAt), tone: PillTone.brand),
                    WhatNow.handInWaits => const Pill(
                      'Waits on this phone',
                      tone: PillTone.warning,
                    ),
                    WhatNow.handedIn => const Pill('Waiting for results', tone: PillTone.accent),
                    WhatNow.resultsOut => const Pill('Results out', tone: PillTone.success),
                    WhatNow.missed => const Pill('Absent'),
                    _ => const Pill('Open now', tone: PillTone.accent),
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

  static String _inDays(DateTime opensAt) => switch (daysFromToday(opensAt)) {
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
