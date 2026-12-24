// AOS26: an icon in a soft circle, above the title of a page with one message.

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';

class CircleIcon extends StatelessWidget {
  const CircleIcon(
    this.icon, {
    super.key,
    this.background = AppColors.bgBrandMuted,
    this.colour = AppColors.textBrand,
  });

  final IconData icon;
  final Color background;
  final Color colour;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(icon, size: 40, color: colour),
      ),
    ),
  );
}
