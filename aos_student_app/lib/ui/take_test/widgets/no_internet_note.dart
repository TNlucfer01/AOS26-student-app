// AOS26: no internet in the middle of a test (T-7): nothing is lost, keep going.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';

class NoInternetNote extends StatelessWidget {
  const NoInternetNote({super.key, this.short = false});

  /// One line, for a small phone.
  final bool short;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSizes.space3,
        vertical: short ? AppSizes.space1 : AppSizes.space2,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgWarningMuted,
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_outlined, size: 20, color: AppColors.textWarningStrong),
          const SizedBox(width: AppSizes.space3),
          Expanded(
            child: Text(
              short
                  ? 'No internet. Keep going.'
                  : 'No internet. Keep going, your answers are saved on this phone.',
              style: AppText.label.copyWith(color: AppColors.textWarningStrong),
            ),
          ),
        ],
      ),
    ),
  );
}
