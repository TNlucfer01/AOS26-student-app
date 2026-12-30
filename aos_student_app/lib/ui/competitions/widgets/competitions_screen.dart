// AOS26: the Competitions tab: the exams to come and the finished ones (C-1),
// or none yet (C-8).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_competition.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/limited_note.dart';
import '../../core/ui/loaded_view.dart';
import '../../core/ui/section_title.dart';
import '../view_models/competitions_viewmodel.dart';
import 'competition_card.dart';

class CompetitionsScreen extends StatelessWidget {
  const CompetitionsScreen({super.key, required this.viewModel, required this.icons});

  final CompetitionsViewModel viewModel;

  /// The bell and the Profile icon.
  final Widget icons;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Competitions'), actions: [icons]),
    body: LoadedView(
      viewModel: viewModel,
      mayDiffer: 'The exam times may have changed.',
      builder: (_) {
        final CompetitionsViewModel(:comingUp, :finished) = viewModel;
        return [
          if (viewModel.limited case final words?) LimitedNote(words),
          if (comingUp.isEmpty && finished.isEmpty)
            const EmptyState(
              icon: Icons.emoji_events_outlined,
              title: 'No competitions yet',
              body: 'Your academy will add you to competitions. Your exam day and time will show here.',
            ),
          if (comingUp.isNotEmpty) const SectionTitle('Coming up', first: true),
          for (final competition in comingUp) _card(competition),
          if (finished.isNotEmpty) SectionTitle('Finished', first: comingUp.isEmpty),
          for (final competition in finished) _card(competition),
        ];
      },
    ),
  );

  Widget _card(StudentCompetition competition) => CompetitionCard(
    competition,
    now: viewModel.whatNow(competition),
    waitingWords: viewModel.waitingWords(competition),
  );
}
