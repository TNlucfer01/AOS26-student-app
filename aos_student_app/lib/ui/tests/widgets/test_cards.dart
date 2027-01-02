// AOS26: one test as Home, the Tests tab and Progress draw it: a card for a
// test to take, a row for a finished one.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_tests.dart';
import '../../../domain/models/what_now.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../../utils/percent.dart';
import '../../../utils/score.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/pill.dart';
import '../../core/ui/title_row.dart';
import '../view_models/tests_viewmodel.dart';
import 'running_test_card.dart';

/// The list loads again by itself when the test's page closes.
void openTest(BuildContext context, TestToTake test) =>
    Navigator.pushNamed(context, Routes.takeTest(test.id));

class TestToTakeCard extends StatelessWidget {
  const TestToTakeCard(this.test, {super.key, required this.viewModel, this.first = true});

  final TestToTake test;

  final TestsViewModel viewModel;

  /// The one to take first has the strong button.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final now = viewModel.whatNow(test);
    return switch (now) {
      WhatNow.handInWaits ||
      WhatNow.handedIn ||
      WhatNow.resultsOut => HandedInTestCard(test, viewModel: viewModel),
      WhatNow.goOn || WhatNow.goOnWhenOnline => RunningTestCard(test, viewModel: viewModel),
      WhatNow.start ||
      WhatNow.startWhenOnline ||
      WhatNow.notYet ||
      WhatNow.missed ||
      WhatNow.unknown => _toStart(context, now),
    };
  }

  Widget _toStart(BuildContext context, WhatNow now) {
    final endsAt = test.endsAt;
    final today = endsAt != null && isToday(endsAt);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The label moves under the name when both don't fit on one line.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSizes.space2,
            runSpacing: AppSizes.space2,
            children: [
              Text(test.name, style: AppText.heading),
              if (endsAt != null)
                Pill(
                  'Ends ${today ? 'today' : formatDayMonth(endsAt)}, ${formatTime(endsAt)}',
                  tone: today ? PillTone.warning : PillTone.brand,
                ),
            ],
          ),
          const SizedBox(height: AppSizes.space2),
          Text(
            [
              '${test.questionCount} sum${test.questionCount == 1 ? '' : 's'}',
              '${test.minutes} minute${test.minutes == 1 ? '' : 's'}',
            ].join(' · '),
            style: AppText.secondary,
          ),
          const SizedBox(height: AppSizes.space4),
          FilledButton(
            key: Key('open-test-${test.id}'),
            style: first ? null : AppTheme.softButton,
            onPressed: now.canOpen ? () => openTest(context, test) : null,
            child: Text(now.canOpen ? 'Start test' : "Start when you're online"),
          ),
        ],
      ),
    );
  }
}

class FinishedTestRow extends StatelessWidget {
  const FinishedTestRow(this.test, {super.key, this.inMarks = false});

  final FinishedTest test;

  /// In Progress, Marks (P-2): with the Level and the accuracy too.
  final bool inMarks;

  @override
  Widget build(BuildContext context) {
    final endedAt = test.endedAt;
    final seconds = test.timeTakenSeconds;
    String facts(String Function(int seconds) time) => [
      if (endedAt != null) formatDayMonth(endedAt),
      if (inMarks) ?test.levelName,
      if (test.missed)
        'ended'
      else if (seconds != null)
        '${inMarks ? '' : 'took '}${time(seconds)}',
    ].join(' · ');
    final marks = Text(
      formatScore(test.score ?? 0, test.outOf ?? 0),
      semanticsLabel: sayScore(test.score ?? 0, test.outOf ?? 0),
      style: AppText.stat.copyWith(color: AppColors.textBrand),
    );
    return InkWell(
      key: Key('finished-test-${test.id}'),
      onTap: test.missed ? null : () => Navigator.pushNamed(context, Routes.marks(test.id)),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.space4),
        child: _Opens(
          opens: !test.missed,
          child: TitleRow(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(test.name, style: AppText.label),
                const SizedBox(height: AppSizes.space1),
                Text(
                  facts(formatDuration),
                  semanticsLabel: facts(sayMinutesSeconds),
                  style: AppText.secondary,
                ),
              ],
            ),
            end: test.missed
                ? const Pill('Missed')
                : inMarks && test.accuracyPercent != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      marks,
                      Text(formatPercent(test.accuracyPercent!), style: AppText.secondary),
                    ],
                  )
                : marks,
          ),
        ),
      ),
    );
  }
}

/// An arrow at the end of a row that opens something, as on a competition.
class _Opens extends StatelessWidget {
  const _Opens({required this.opens, required this.child});

  final bool opens;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: child),
      if (opens) ...[
        const SizedBox(width: AppSizes.space2),
        const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      ],
    ],
  );
}
