// AOS26: the yellow card for an exam that is open now (H-3, C-3).

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';

class AccentCard extends StatelessWidget {
  const AccentCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: AppSizes.space4),
    padding: const EdgeInsets.all(AppSizes.space4),
    decoration: BoxDecoration(
      color: AppColors.bgAccentSubtle,
      border: Border.all(color: AppColors.bgAccent),
      borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}
