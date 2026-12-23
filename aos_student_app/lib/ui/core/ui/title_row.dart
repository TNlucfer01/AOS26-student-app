// AOS26: a title with something at its end, such as a test and its marks.

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';

/// The end moves under the title when the letters are too big for one line.
class TitleRow extends StatelessWidget {
  const TitleRow({super.key, required this.title, this.end});

  final Widget title;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(1) > 1.5) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          const SizedBox(height: AppSizes.space2),
          ?end,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: title),
        const SizedBox(width: AppSizes.space2),
        ?end,
      ],
    );
  }
}
