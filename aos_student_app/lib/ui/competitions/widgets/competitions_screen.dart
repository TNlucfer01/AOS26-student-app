// AOS26: the Competitions tab: the exams to come and the finished ones (C-1),
// or none yet (C-8).

import 'package:material_ui/material_ui.dart';

import '../../core/command_api_error.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/empty_state.dart';
import '../../core/ui/limited_note.dart';
import '../../core/ui/load_view.dart';
import '../../core/ui/not_newest.dart';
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
    body: ListenableBuilder(
      listenable: Listenable.merge([viewModel, viewModel.load]),
      builder: (context, _) {
        if (!viewModel.loaded) return LoadPage(load: viewModel.load);
        final CompetitionsViewModel(:comingUp, :finished) = viewModel;
        return RefreshIndicator(
          onRefresh: viewModel.load.execute,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSizes.space4),
            children: [
              if (viewModel.limited case final words?) LimitedNote(words),
              if (viewModel.failed)
                NotNewest(
                  'The exam times may have changed.',
                  offline: viewModel.offline,
                  shut: viewModel.load.shutReason,
                ),
              if (comingUp.isEmpty && finished.isEmpty)
                const EmptyState(
                  icon: Icons.emoji_events_outlined,
                  title: 'No competitions yet',
                  body: 'Your academy enters you. The exam day and your slot will show here.',
                ),
              if (comingUp.isNotEmpty) const SectionTitle('Coming up', first: true),
              for (final competition in comingUp) CompetitionCard(competition),
              if (finished.isNotEmpty) SectionTitle('Finished', first: comingUp.isEmpty),
              for (final competition in finished) CompetitionCard(competition),
            ],
          ),
        );
      },
    ),
  );
}
