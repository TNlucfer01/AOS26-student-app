// AOS26: on Home while the student's Slot is open (H-3).

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/competition_entry.dart';
import '../../../routing/routes.dart';
import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';

class ExamCard extends StatelessWidget {
  const ExamCard(this.exam, {super.key});

  final CompetitionEntry exam;

  @override
  Widget build(BuildContext context) {
    final inTime = DateTime.now().isBefore(exam.startBy);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.space4),
      padding: const EdgeInsets.all(AppSizes.space4),
      decoration: BoxDecoration(
        color: AppColors.bgAccentSubtle,
        border: Border.all(color: AppColors.bgAccent),
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_outlined, color: AppColors.textAccentStrong),
              const SizedBox(width: AppSizes.space3),
              Expanded(child: Text(exam.name, style: AppText.title)),
            ],
          ),
          const SizedBox(height: AppSizes.space2),
          Text(
            'Your slot is open until ${formatTime(exam.closesAt)}.'
            '${inTime ? ' Start by ${formatTime(exam.startBy)} to get the full ${exam.minutes} minutes.' : ''}',
            style: AppText.body,
          ),
          const SizedBox(height: AppSizes.space4),
          FilledButton(
            key: const Key('go-to-exam'),
            style: AppTheme.accentButton,
            onPressed: () => Navigator.pushNamed(context, Routes.competition(exam.id)),
            child: const Text('Go to exam'),
          ),
        ],
      ),
    );
  }
}
