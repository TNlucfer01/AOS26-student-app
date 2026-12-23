// AOS26: a clock and the time left, wherever a running test shows.

import 'package:material_ui/material_ui.dart';

import '../../../utils/dates.dart';
import '../themes/app_theme.dart';

class TimeLeft extends StatelessWidget {
  const TimeLeft(
    this.seconds, {
    super.key,
    this.words = '',
    this.colour = AppColors.textBrandStrong,
  });

  final int seconds;

  /// Below this it turns red (C-4).
  static const lastMinute = 60;

  /// After the time, such as " left".
  final String words;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    final colour = seconds < lastMinute ? AppColors.textDangerStrong : this.colour;
    return Semantics(
      label: '${seconds ~/ 60} minutes ${seconds % 60} seconds left',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule, size: 20, color: colour),
          const SizedBox(width: AppSizes.space2),
          Text(
            '${formatMinutesSeconds(seconds)}$words',
            style: AppText.heading.copyWith(
              color: colour,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
