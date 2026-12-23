// AOS26: the Level now on the bead rod, and every Level before it with its
// date (P-3).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/level_change.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/app_card.dart';
import '../../core/ui/level_rod.dart';
import '../../core/ui/pill.dart';
import '../../core/ui/title_row.dart';

class LevelsView extends StatelessWidget {
  const LevelsView(this.levels, {super.key});

  /// Newest first, never empty.
  final List<LevelChange> levels;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(levels.first.levelName, style: AppText.title),
            const SizedBox(height: AppSizes.space3),
            LevelRod(level: levels.first.level, onBrand: false),
            const SizedBox(height: AppSizes.space3),
            const Text(
              'Each bead is a level, from Pre-level to Level 8.',
              style: AppText.secondary,
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSizes.space3),
      AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (i, level) in levels.indexed) ...[
              if (i > 0)
                const Divider(height: 1, indent: AppSizes.space4, endIndent: AppSizes.space4),
              _LevelRow(level, now: i == 0, joined: i == levels.length - 1),
            ],
          ],
        ),
      ),
      const SizedBox(height: AppSizes.space4),
      const Text(
        'Your academy decides when you move up.',
        style: AppText.secondary,
        textAlign: TextAlign.center,
      ),
    ],
  );
}

class _LevelRow extends StatelessWidget {
  const _LevelRow(this.change, {required this.now, required this.joined});

  final LevelChange change;

  /// The Level the student is at.
  final bool now;

  /// Their first Level.
  final bool joined;

  @override
  Widget build(BuildContext context) {
    final LevelChange(:level, :levelName, :since) = change;
    final day = formatDate(since);
    return Padding(
      padding: const EdgeInsets.all(AppSizes.space4),
      child: Row(
        children: [
          // The name beside it says the same.
          ExcludeSemantics(
            child: CircleAvatar(
              radius: 20,
              backgroundColor: now ? AppColors.bgAccent : AppColors.bgBrand,
              child: FittedBox(
                child: Text(
                  level == 0 ? 'P' : '$level',
                  style: AppText.heading.copyWith(
                    color: now ? AppColors.textOnAccent : AppColors.textOnBrand,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.space3),
          Expanded(
            child: TitleRow(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(levelName, style: AppText.label),
                  const SizedBox(height: AppSizes.space1),
                  Text(
                    joined
                        ? 'Joined $day'
                        : now
                        ? 'Since $day'
                        : 'From $day',
                    style: AppText.secondary,
                  ),
                ],
              ),
              end: now
                  ? const Pill('You are here', tone: PillTone.accent)
                  : const Icon(Icons.check, color: AppColors.textSuccess, semanticLabel: 'Done'),
            ),
          ),
        ],
      ),
    );
  }
}
