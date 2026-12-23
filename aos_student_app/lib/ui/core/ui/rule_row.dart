// AOS26: one rule with its icon, before a test (T-3) and an exam (C-2, C-3).

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';

class RuleRow extends StatelessWidget {
  const RuleRow(this.icon, this.words, {super.key});

  final IconData icon;
  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSizes.space4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.textBrand),
        const SizedBox(width: AppSizes.space3),
        Expanded(child: Text(words, style: AppText.body)),
      ],
    ),
  );
}

/// How a test and an exam both work.
const takingRules = [
  RuleRow(Icons.assignment_outlined, 'One sum at a time. Type the answer, then press Save & next.'),
  RuleRow(
    Icons.chevron_right,
    'Too hard? Press Skip. Press Skipped at the top to come back to it.',
  ),
  RuleRow(Icons.schedule, 'The timer keeps running, even if you close the app.'),
];
