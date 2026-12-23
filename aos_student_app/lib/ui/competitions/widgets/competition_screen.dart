// AOS26: one Competition: the exam times and rules (C-2), or that the Slot was
// missed (C-7).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/competition_entry.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/load_view.dart';
import '../../core/ui/page_with_button.dart';
import '../../core/ui/section_title.dart';
import '../view_models/competitions_viewmodel.dart';

class CompetitionScreen extends StatelessWidget {
  const CompetitionScreen({super.key, required this.viewModel, required this.competitionId});

  final CompetitionsViewModel viewModel;
  final int competitionId;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewModel, viewModel.load]),
    builder: (context, _) {
      final entry = viewModel.find(competitionId);
      return switch (entry?.state) {
        EntryState.coming || EntryState.open => _BeforeTheExam(entry!),
        final state => Scaffold(
          appBar: AppBar(title: Text(entry?.name ?? 'Competition')),
          body: state == null && !viewModel.loaded
              ? LoadPage(load: viewModel.load)
              : Center(child: SingleChildScrollView(child: _news(state, entry))),
        ),
      };
    },
  );

  Widget _news(EntryState? state, CompetitionEntry? entry) => switch (state) {
    EntryState.absent => EmptyState(
      icon: Icons.calendar_today_outlined,
      title: 'You missed this exam',
      body:
          'Your slot was ${formatDayMonth(entry!.opensAt)}, '
          "${formatSlot(entry.opensAt, entry.closesAt)}. You're marked Absent, so there are no "
          'marks or rank.',
    ),
    EntryState.resultsOut => const EmptyState(
      icon: Icons.emoji_events_outlined,
      title: 'The results are out',
      body: 'Ask your academy for your marks and rank.',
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
  const _BeforeTheExam(this.entry);

  final CompetitionEntry entry;

  @override
  Widget build(BuildContext context) {
    final CompetitionEntry(:name, :state, :opensAt, :closesAt, :minutes) = entry;
    return PageWithButton(
      title: name,
      // Start exam comes with ticket #24.
      button: state == EntryState.open
          ? Text(
              'Your slot is open until ${formatTime(closesAt)}.',
              style: AppText.label,
              textAlign: TextAlign.center,
            )
          : FilledButton(
              onPressed: null,
              child: Text('Opens ${formatDayMonth(opensAt)}, ${formatTime(opensAt)}'),
            ),
      children: [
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
                '${entry.questionCount} questions · $minutes minutes',
                'Your paper, for ${entry.levelName}',
              ),
            ],
          ),
        ),
        const SectionTitle('Good to know'),
        _Rule(
          Icons.schedule,
          'Start by ${formatTime(entry.startBy)} to get the full $minutes minutes. The exam '
          'stops at ${formatTime(closesAt)}.',
        ),
        const _Rule(
          Icons.wifi_off_outlined,
          'Stay online. Only answers that reach us before the time ends count.',
        ),
        const _Rule(
          Icons.warning_amber_rounded,
          "If you miss your slot, you're marked Absent and can't take it later.",
        ),
        const _Rule(
          Icons.emoji_events_outlined,
          'Marks and rank show here when Markitech releases the results.',
        ),
      ],
    );
  }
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

class _Rule extends StatelessWidget {
  const _Rule(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.space3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.textBrand),
        const SizedBox(width: AppSizes.space3),
        Expanded(child: Text(text, style: AppText.body)),
      ],
    ),
  );
}
