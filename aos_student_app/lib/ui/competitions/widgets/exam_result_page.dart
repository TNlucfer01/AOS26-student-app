// AOS26: the result of an exam: the rank in the Level, marks and time (C-6).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_competition.dart';
import '../../../utils/dates.dart';
import '../../../utils/score.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/accent_card.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/fact_row.dart';

class ExamResultPage extends StatelessWidget {
  const ExamResultPage(this.competition, {super.key, required this.note, required this.onRefresh});

  /// One whose results are out.
  final StudentCompetition competition;

  /// Says when it may be old.
  final Widget note;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final ExamResult(:score, :outOf, :timeTakenSeconds, :rankInLevel) = competition.result!;
    return Scaffold(
      appBar: AppBar(title: Text(competition.name)),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSizes.space4),
          children: [
            note,
            AccentCard(
              children: [
                const Icon(
                  Icons.emoji_events_outlined,
                  size: 40,
                  color: AppColors.textWarningStrong,
                ),
                // Smaller rather than broken in the middle of the word.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Rank $rankInLevel', style: AppText.huge),
                ),
                Text(
                  'in ${competition.levelName}',
                  style: AppText.heading.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.space4),
              child: Column(
                children: [
                  FactRow(
                    Icons.check,
                    formatScore(score, outOf),
                    'Marks',
                    spoken: sayScore(score, outOf),
                  ),
                  const Divider(height: 1),
                  FactRow(
                    Icons.schedule,
                    formatDuration(timeTakenSeconds),
                    'Time taken',
                    spoken: sayMinutesSeconds(timeTakenSeconds),
                  ),
                  const Divider(height: 1),
                  FactRow(
                    Icons.calendar_today_outlined,
                    formatLongDay(competition.opensAt),
                    'Exam day',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
