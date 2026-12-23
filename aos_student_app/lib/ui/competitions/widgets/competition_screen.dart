// AOS26: one Competition: the exam times and rules (C-2), Start exam (C-3), or
// that the Slot was missed (C-7).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_competition.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/command_api_error.dart';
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
      final notNewest = viewModel.loaded && viewModel.failed
          ? NotNewest(
              'The exam times may have changed.',
              offline: viewModel.offline,
              shut: viewModel.load.shutReason,
            )
          : null;
      return switch (competition?.state) {
        CompetitionState.coming ||
        CompetitionState.open when !viewModel.handInWaits(competitionId) => _BeforeTheExam(
          competition!,
          notNewest: notNewest,
          justOpened: () => viewModel.justOpened,
          onRefresh: viewModel.load.execute,
        ),
        final state => Scaffold(
          appBar: AppBar(title: Text(competition?.name ?? 'Competition')),
          body: RefreshIndicator(
            onRefresh: viewModel.load.execute,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (state != null) SliverToBoxAdapter(child: notNewest),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: _news(state, competition)),
                ),
              ],
            ),
          ),
        ),
      };
    },
  );

  Widget _news(CompetitionState? state, StudentCompetition? competition) => switch (state) {
    CompetitionState.open => const EmptyState(
      icon: Icons.wifi_off_outlined,
      title: 'Your exam waits on this phone',
      body: 'It is sent when the internet is back. Only answers that reach us before the time ends count.',
    ),
    CompetitionState.absent => EmptyState(
      icon: Icons.calendar_today_outlined,
      title: 'You missed this exam',
      body:
          'Your slot was ${formatDayMonth(competition!.opensAt)}, '
          "${formatSlot(competition.opensAt, competition.closesAt)}. You're marked Absent, so there are no "
          'marks or rank.',
    ),
    CompetitionState.resultsOut => const EmptyState(
      icon: Icons.emoji_events_outlined,
      title: 'The results are out',
      body: 'Ask your academy for your marks and rank.',
    ),
    // Only the newest list can say that it is gone.
    null when !viewModel.loaded || viewModel.failed || viewModel.load.running => LoadView(
      loading: viewModel.load.running || !viewModel.failed,
      offline: viewModel.offline,
      shut: viewModel.load.shutReason,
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
      body: 'Marks and rank show here when Markitech releases the results.',
    ),
  };
}

class _BeforeTheExam extends StatelessWidget {
  const _BeforeTheExam(
    this.competition, {
    required this.notNewest,
    required this.onRefresh,
    required this.justOpened,
  });

  final StudentCompetition competition;

  /// Says that the times may be old, or null.
  final Widget? notNewest;
  final Future<void> Function() onRefresh;
  final bool Function() justOpened;

  @override
  Widget build(BuildContext context) {
    final StudentCompetition(:name, :state, :opensAt, :closesAt, :minutes) = competition;
    final open = state == CompetitionState.open;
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
        ?notNewest,
        if (open) _SlotOpen(competition),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.space4),
          child: Column(
            children: [
              _Fact(Icons.calendar_today_outlined, formatLongDay(opensAt), 'Exam day'),
              const Divider(height: 1),
              _Fact(Icons.schedule, formatSlot(opensAt, closesAt), 'Your slot'),
              const Divider(height: 1),
              _Fact(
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

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.fact, this.what);

  final IconData icon;
  final String fact;
  final String what;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.space3),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textBrand),
          const SizedBox(width: AppSizes.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fact, style: AppText.label),
                const SizedBox(height: AppSizes.space1),
                Text(what, style: AppText.secondary),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
