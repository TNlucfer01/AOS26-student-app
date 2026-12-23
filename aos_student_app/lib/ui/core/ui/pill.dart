// AOS26: a small rounded label, such as "Ends today" or "Missed".

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';

enum PillTone {
  neutral(AppColors.bgSubtle, AppColors.textSecondary),
  brand(AppColors.bgBrandMuted, AppColors.textBrandStrong),
  success(AppColors.bgSuccessMuted, AppColors.textSuccess),
  warning(AppColors.bgWarningMuted, AppColors.textWarningStrong),
  accent(AppColors.bgAccentMuted, AppColors.textAccentStrong);

  const PillTone(this.background, this.text);

  final Color background;
  final Color text;
}

class Pill extends StatelessWidget {
  const Pill(this.words, {super.key, this.tone = PillTone.neutral});

  final String words;
  final PillTone tone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: AppSizes.space1),
    decoration: BoxDecoration(
      color: tone.background,
      borderRadius: BorderRadius.circular(AppSizes.radiusPill),
    ),
    child: Text(words, style: AppText.caption.copyWith(color: tone.text)),
  );
}
