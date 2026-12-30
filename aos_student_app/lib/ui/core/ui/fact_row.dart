// AOS26: one fact with its icon, such as the exam day of a Competition or the
// average of a month.

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';

class FactRow extends StatelessWidget {
  const FactRow(this.icon, this.fact, this.what, {super.key, this.spoken});

  final IconData icon;
  final String fact;
  final String what;

  /// How a screen reader says [fact], when that is different.
  final String? spoken;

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
                Text(fact, semanticsLabel: spoken, style: AppText.label),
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
