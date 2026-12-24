// AOS26: one Competition: the exam times and rules (C-2), Start exam (C-3), the
// result (C-6), or that the Slot was missed (C-7).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/freshness.dart';
import '../../../domain/models/student_competition.dart';
import '../../../domain/models/what_now.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/accent_card.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/load_view.dart';
import '../../core/ui/not_newest.dart';
import '../../core/ui/page_with_button.dart';
import '../../core/ui/rule_row.dart';
import '../../core/ui/section_title.dart';
import '../view_models/competitions_viewmodel.dart';
import 'exam_result_page.dart';
import 'fact_row.dart';
import 'open_words.dart';

class CompetitionScreen extends StatelessWidget {
  const CompetitionScreen({super.key, required this.viewModel, required this.competitionId});

  final CompetitionsViewModel viewModel;
  final int competitionId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewModel, viewModel.load]),
    builder: (context, _) {
      final competition = viewModel.find(competitionId);
      final now = competition == null ? null : viewModel.whatNow(competition);
      final notNewest = NotNewest(
        viewModel.freshness,
        now == WhatNow.handedIn ? 'The results may be out.' : 'The exam times may have changed.',
      );
      return switch (now) {
        WhatNow.notYet || WhatNow.start || WhatNow.goOn => _BeforeTheExam(
          competition!,
          open: now!.canOpen,
          notNewest: notNewest,
          justOpened: () => viewModel.justOpened,
          onRefresh: viewModel.load.execute,
        ),
        WhatNow.resultsOut when competition?.result != null => ExamResultPage(
          competition!,
          onRefresh: viewModel.load.execute,
        ),
        _ => Scaffold(
          appBar: AppBar(title: Text(competition?.name ?? 'Competition')),
          body: RefreshIndicator(
            onRefresh: viewModel.load.execute,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (now != null) SliverToBoxAdapter(child: notNewest),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: _news(now, competition)),
                ),
              ],
            ),
          ),
        ),
      };
    },
  );

  Widget _news(WhatNow? now, StudentCompetition? competition) => switch (now) {
    WhatNow.handInWaits => const EmptyState(
      icon: Icons.wifi_off_outlined,
      title: 'Your exam waits on this phone',
      body: 'It is sent when the internet is back. Only answers that reach us before the time ends count.',
    ),
    WhatNow.missed => EmptyState(
      icon: Icons.calendar_today_outlined,
      title: 'You missed this exam',
      body:
          'Your slot was ${formatDayMonth(competition!.opensAt)}, '
          "${formatSlot(competition.opensAt, competition.closesAt)}. You're marked Absent, so there are no "
          'marks or rank.',
    ),
    // Only the newest list can say that it is gone.
    null when viewModel.refreshing || viewModel.freshness is! Fresh => LoadView(
      viewModel.refreshing ? const Loading() : viewModel.freshness,
      onRetry: viewModel.load.execute,
    ),
    null => const EmptyState(
      icon: Icons.emoji_events_outlined,
      title: "You aren't in this competition any more",
      body: 'Ask your academy if you think this is wrong.',
    ),
    _ => const EmptyState(
      icon: Icons.emoji_events_outlined,
      title: 'Handed in',
      body: "Marks and rank show here when Markitech releases the results. You'll get a message.",
    ),
  };
}

class _BeforeTheExam extends StatelessWidget {
  const _BeforeTheExam(
    this.competition, {
    required this.open,
    required this.notNewest,
    required this.onRefresh,
    required this.justOpened,
  });

  final StudentCompetition competition;

  /// The Slot is open.
  final bool open;

  /// Says when the times may be old.
  final Widget notNewest;
  final Future<void> Function() onRefresh;
  final bool Function() justOpened;

  @override
  Widget build(BuildContext context) {
    final StudentCompetition(:name, :opensAt, :closesAt, :minutes) = competition;
    return PageWithButton(
      title: name,
      onRefresh: onRefresh,
      button: open
          ? FilledButton(
              key: const Key('start-exam'),
              style: AppTheme.accentButton,
              onPressed: () {
                if (justOpened()) return;
                Navigator.pushNamed(context, Routes.sitExam(competition.id));
              },
              child: Text(competition.started ? 'Continue exam' : 'Start exam'),
            )
          : FilledButton(
              onPressed: null,
              child: Text('Opens ${formatDayMonth(opensAt)}, ${formatTime(opensAt)}'),
            ),
      children: [
        notNewest,
        if (open) _SlotOpen(competition),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.space4),
          child: Column(
            children: [
              FactRow(Icons.calendar_today_outlined, formatLongDay(opensAt), 'Exam day'),
              const Divider(height: 1),
              FactRow(Icons.schedule, formatSlot(opensAt, closesAt), 'Your slot'),
              const Divider(height: 1),
              FactRow(
                Icons.assignment_outlined,
                '${competition.questionCount} questions · $minutes minutes',
                'Your paper, for ${competition.levelName}',
              ),
            ],
          ),
        ),
        if (open) ...const [SectionTitle('How it works'), ...takingRules, _stayOnline] else ...[
          const SectionTitle('Good to know'),
          RuleRow(
            Icons.schedule,
            'Start by ${formatTime(competition.startBy)} to get the full $minutes minutes. The '
            'exam stops at ${formatTime(closesAt)}.',
          ),
          _stayOnline,
          const RuleRow(
            Icons.warning_amber_rounded,
            "If you miss your slot, you're marked Absent and can't take it later.",
          ),
          const RuleRow(
            Icons.emoji_events_outlined,
            'Marks and rank show here when Markitech releases the results.',
          ),
        ],
      ],
    );
  }

  static const _stayOnline = RuleRow(
    Icons.wifi_off_outlined,
    'Stay online. Only answers that reach us before the time ends count.',
  );
}

/// At the top while the Slot is open (C-3).
class _SlotOpen extends StatelessWidget {
  const _SlotOpen(this.competition);

  final StudentCompetition competition;

  @override
  Widget build(BuildContext context) => AccentCard(
    children: [
      Text(
        competition.started ? 'Your exam is running' : 'Your slot is open',
        style: AppText.title,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AppSizes.space2),
      Text(openWords(competition), style: AppText.body, textAlign: TextAlign.center),
    ],
  );
}
