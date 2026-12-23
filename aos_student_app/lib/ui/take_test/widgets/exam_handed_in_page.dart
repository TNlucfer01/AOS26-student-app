// AOS26: the exam is handed in (C-5). No marks: they come for everyone at once.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';
import '../../core/ui/page_with_button.dart';

class ExamHandedInPage extends StatelessWidget {
  const ExamHandedInPage({super.key, required this.title});

  /// The Competition's name.
  final String title;

  @override
  Widget build(BuildContext context) => PageWithButton(
    title: title,
    centered: true,
    button: FilledButton(
      key: const Key('exam-done'),
      onPressed: () => Navigator.pop(context),
      child: const Text('Done'),
    ),
    children: [
      const CircleIcon(
        Icons.check,
        background: AppColors.bgBrandMuted,
        colour: AppColors.textBrand,
      ),
      const SizedBox(height: AppSizes.space5),
      Semantics(
        liveRegion: true,
        child: const Text('Exam handed in', style: AppText.title, textAlign: TextAlign.center),
      ),
      const SizedBox(height: AppSizes.space3),
      Text(
        'Your marks and rank show on the Competitions tab when Markitech releases the results. '
        "You'll get a message.",
        style: AppText.body.copyWith(color: AppColors.textSecondary),
        textAlign: TextAlign.center,
      ),
    ],
  );
}
