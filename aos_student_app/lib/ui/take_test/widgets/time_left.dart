// AOS26: a clock and the time left, on every page while a test runs.

import 'package:material_ui/material_ui.dart';

import '../../../utils/dates.dart';
import '../../core/themes/app_theme.dart';

class TimeLeft extends StatelessWidget {
  const TimeLeft(this.seconds, {super.key, this.words = ''});

  final int seconds;

  /// After the time, such as " left".
  final String words;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${seconds ~/ 60} minutes ${seconds % 60} seconds left',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.schedule, size: 20, color: AppColors.textBrandStrong),
        const SizedBox(width: AppSizes.space2),
        Text(
          '${formatMinutesSeconds(seconds)}$words',
          style: AppText.heading.copyWith(
            color: AppColors.textBrandStrong,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}
