// AOS26: one test as Home and the Tests tab draw it: a card for a test to
// take, a row for a finished one.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/pill.dart';

class TestToTakeCard extends StatelessWidget {
  const TestToTakeCard(this.test, {super.key, required this.offline, this.first = true});

  final TestToTake test;

  /// A test can only start with internet (H-5).
  final bool offline;

  /// The one to take first has the strong button.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final endsAt = test.endsAt;
    final today = endsAt != null && isSameDay(endsAt, DateTime.now());
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TitleRow(
            title: Text(test.name, style: AppText.heading),
            end: endsAt == null
                ? null
                : Pill(
                    today ? 'Ends today' : 'Ends ${formatDayMonth(endsAt)}',
                    tone: today ? PillTone.warning : PillTone.brand,
                  ),
          ),
          const SizedBox(height: AppSizes.space2),
          Text(
            [
              '${test.questionCount} questions',
              '${test.minutes} minutes',
              if (endsAt != null) 'until ${formatTime(endsAt)}',
            ].join(' · '),
            style: AppText.secondary,
          ),
          const SizedBox(height: AppSizes.space4),
          FilledButton(
            key: Key('open-test-${test.id}'),
            style: first
                ? null
                : FilledButton.styleFrom(
                    backgroundColor: AppColors.bgBrandMuted,
                    foregroundColor: AppColors.textBrandStrong,
                  ),
            onPressed: offline
                ? null
                : () => Navigator.pushNamed(context, Routes.takeTest(test.id)),
            child: Text(offline ? "Start when you're online" : 'Start test'),
          ),
        ],
      ),
    );
  }
}

class FinishedTestRow extends StatelessWidget {
  const FinishedTestRow(this.test, {super.key});

  final FinishedTest test;

  @override
  Widget build(BuildContext context) {
    final endedAt = test.endedAt;
    final seconds = test.timeTakenSeconds;
    return Padding(
      padding: const EdgeInsets.all(AppSizes.space4),
      child: _TitleRow(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(test.name, style: AppText.label),
            const SizedBox(height: AppSizes.space1),
            Text(
              [
                if (endedAt != null) formatDayMonth(endedAt),
                if (test.missed)
                  'ended'
                else if (seconds != null)
                  '${formatMinutesSeconds(seconds)} taken',
              ].join(' · '),
              style: AppText.secondary,
            ),
          ],
        ),
        end: test.missed
            ? const Pill('Missed')
            : Text(
                '${test.score ?? 0}/${test.outOf ?? 0}',
                semanticsLabel: '${test.score ?? 0} out of ${test.outOf ?? 0}',
                style: AppText.stat.copyWith(color: AppColors.textBrand),
              ),
      ),
    );
  }
}

/// A title with something at its end, which moves under it when the letters
/// are too big for one line.
class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.title, this.end});

  final Widget title;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(1) > 1.5) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          const SizedBox(height: AppSizes.space2),
          ?end,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: title),
        const SizedBox(width: AppSizes.space2),
        ?end,
      ],
    );
  }
}
