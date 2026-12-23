// AOS26: on Home while the student's Slot is open (H-3).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/student_competition.dart';
import '../../../routing/routes.dart';
import '../../competitions/widgets/open_words.dart';
import '../../core/themes/app_theme.dart';
import '../../core/ui/accent_card.dart';

class ExamCard extends StatelessWidget {
  const ExamCard(this.exam, {super.key});

  final StudentCompetition exam;

  @override
  Widget build(BuildContext context) => AccentCard(
    children: [
      Row(
        children: [
          const Icon(Icons.emoji_events_outlined, color: AppColors.textAccentStrong),
          const SizedBox(width: AppSizes.space3),
          Expanded(child: Text(exam.name, style: AppText.title)),
        ],
      ),
      const SizedBox(height: AppSizes.space2),
      Text(openWords(exam), style: AppText.body),
      const SizedBox(height: AppSizes.space4),
      FilledButton(
        key: const Key('go-to-exam'),
        style: AppTheme.accentButton,
        onPressed: () => Navigator.pushNamed(context, Routes.competition(exam.id)),
        child: const Text('Go to exam'),
      ),
    ],
  );
}
