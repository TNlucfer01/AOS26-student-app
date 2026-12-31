// AOS26: one Competition: the exam times and rules (C-2), Start exam (C-3), the
// result (C-6), or that the Slot was missed (C-7).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/found.dart';
import '../../../domain/models/student_competition.dart';
import '../../../domain/models/what_now.dart';
import '../../../domain/models/wire.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/accent_card.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/fact_row.dart';
import '../../core/ui/load_view.dart';
import '../../core/ui/old_note.dart';
import '../../core/ui/page_with_button.dart';
import '../../core/ui/rule_row.dart';
import '../../core/ui/section_title.dart';
import '../../core/ui/settled_button.dart';
import '../../take_test/view_models/sitting_rules.dart';
import '../view_models/competitions_viewmodel.dart';
import 'exam_result_page.dart';
import 'open_words.dart';

class CompetitionScreen extends StatelessWidget {
  const CompetitionScreen({super.key, required this.viewModel, required this.competitionId});

  final CompetitionsViewModel viewModel;
  final int competitionId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => switch (viewModel.find(competitionId)) {
      Here(value: final competition) => _page(competition),
      Gone() => _news(
        'Competition',
        const EmptyState(
          icon: Icons.emoji_events_outlined,
          title: "You aren't in this competition any more",
          body: 'Ask your academy if you think this is wrong.',
        ),
      ),
      NotKnownYet(:final freshness) => _news(
        'Competition',
        LoadView(freshness, onRetry: viewModel.load.execute),
      ),
    },
  );

  Widget _page(StudentCompetition competition) {
    final now = viewModel.whatNow(competition);
    const times = 'The exam times may have changed.';
    return switch (now) {
      WhatNow.notYet || WhatNow.start || WhatNow.goOn => _BeforeTheExam(
        competition,
        now: now,
        note: OldNote(viewModel, mayDiffer: times),
        onRefresh: viewModel.load.execute,
      ),
      WhatNow.resultsOut when competition.result != null => ExamResultPage(
        competition,
        note: OldNote(viewModel),
        onRefresh: viewModel.load.execute,
      ),
      WhatNow.handInWaits => _news(
        competition.name,
        mayDiffer: times,
        EmptyState(
          icon: Icons.wifi_off_outlined,
          title: 'Your answers are not sent yet',
          body: viewModel.waitingWords(competition),
        ),
      ),
      WhatNow.missed => _news(
        competition.name,
        EmptyState(
          icon: Icons.calendar_today_outlined,
          title: 'You missed this exam',
          body:
              'Your exam was on ${formatDayMonth(competition.opensAt)}, '
              '${formatSlot(competition.opensAt, competition.closesAt)}. You did not take it, so '
              'there are no marks or rank.',
        ),
      ),
      WhatNow.unknown => _news(
        competition.name,
        const EmptyState(
          icon: Icons.system_update,
          title: 'You need a newer app',
          body: updateTheApp,
        ),
      ),
      // Out, but not in words this app can read.
      WhatNow.resultsOut => _news(
        competition.name,
        const EmptyState(
          icon: Icons.emoji_events_outlined,
          title: 'The results are out',
          body: updateTheApp,
        ),
      ),
      // An exam is never "when online": it opens while its Slot is open.
      WhatNow.handedIn ||
      WhatNow.startWhenOnline ||
      WhatNow.goOnWhenOnline => _news(
        competition.name,
        mayDiffer: 'The results may be out.',
        const EmptyState(
          icon: Icons.emoji_events_outlined,
          title: 'Submitted',
          body: SittingRules.resultsLater,
        ),
      ),
    };
  }

  /// A page with one thing to tell, in the middle.
  Widget _news(String title, Widget news, {String? mayDiffer}) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: RefreshIndicator(
      onRefresh: viewModel.load.execute,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: OldNote(
              viewModel,
              mayDiffer: mayDiffer,
              padding: const EdgeInsets.all(AppSizes.space4),
            ),
          ),
          SliverFillRemaining(hasScrollBody: false, child: Center(child: news)),
        ],
      ),
    ),
  );
}

class _BeforeTheExam extends StatelessWidget {
  const _BeforeTheExam(
    this.competition, {
    required this.now,
    required this.note,
    required this.onRefresh,
  });

  final StudentCompetition competition;

  /// Not yet, start, or go on.
  final WhatNow now;

  /// Says when the times may be old.
  final Widget note;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final StudentCompetition(:name, :opensAt, :closesAt, :minutes) = competition;
    final open = now.canOpen;
    final started = now == WhatNow.goOn;
    return PageWithButton(
      title: name,
      onRefresh: onRefresh,
      button: open
          ? SettledButton(
              builder: (settled) => FilledButton(
                key: const Key('start-exam'),
                style: AppTheme.accentButton,
                onPressed: settled(
                  () => Navigator.pushNamed(context, Routes.sitExam(competition.id)),
                ),
                child: Text(started ? 'Continue exam' : 'Start exam'),
              ),
            )
          : FilledButton(
              onPressed: null,
              child: Text('Opens ${formatDayMonth(opensAt)}, ${formatTime(opensAt)}'),
            ),
      children: [
        note,
        if (open) _SlotOpen(competition, started: started),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.space4),
          child: Column(
            children: [
              FactRow(Icons.calendar_today_outlined, formatLongDay(opensAt), 'Exam day'),
              const Divider(height: 1),
              FactRow(Icons.schedule, formatSlot(opensAt, closesAt), 'Exam time'),
              const Divider(height: 1),
              FactRow(
                Icons.assignment_outlined,
                '${competition.questionCount} sum${competition.questionCount == 1 ? '' : 's'} · $minutes minutes',
                'For ${competition.levelName}',
              ),
            ],
          ),
        ),
        if (open) ...[
          const SectionTitle('How it works'),
          ...takingRules,
          _stayOnline,
        ] else ...[
          const SectionTitle('Good to know'),
          RuleRow(
            Icons.schedule,
            'Start by ${formatTime(competition.startBy)} to get the full $minutes minutes. The '
            'exam stops at ${formatTime(closesAt)}.',
          ),
          _stayOnline,
          const RuleRow(
            Icons.warning_amber_rounded,
            "If you miss your exam time, you can't take the exam later.",
          ),
          const RuleRow(Icons.emoji_events_outlined, SittingRules.resultsLater),
        ],
      ],
    );
  }

  static final _stayOnline = RuleRow(Icons.wifi_off_outlined, SittingRules.exam.openWords);
}

/// At the top while the Slot is open (C-3).
class _SlotOpen extends StatelessWidget {
  const _SlotOpen(this.competition, {required this.started});

  final StudentCompetition competition;
  final bool started;

  @override
  Widget build(BuildContext context) => AccentCard(
    children: [
      Text(
        started ? 'Your exam has started' : 'Your exam is open',
        style: AppText.title,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AppSizes.space2),
      Text(openWords(competition), style: AppText.body, textAlign: TextAlign.center),
    ],
  );
}
