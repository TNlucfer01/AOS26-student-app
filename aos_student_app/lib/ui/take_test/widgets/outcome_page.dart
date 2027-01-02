// AOS26: "this is what happened" during a test or exam: an icon, a title that a
// screen reader says at once, a sentence and what to do now.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';
import '../../core/ui/circle_icon.dart';
import '../../core/ui/page_with_button.dart';

class OutcomePage extends StatelessWidget {
  const OutcomePage({
    super.key,
    this.title,
    this.top,
    this.icon,
    required this.headline,
    this.words,
    this.error,
    required this.button,
    this.more = const [],
  });

  /// The blue bar with the back arrow; none without it.
  final String? title;

  /// Stays above the page, at the start of the line.
  final Widget? top;
  final CircleIcon? icon;
  final String headline;
  final String? words;
  final String? error;
  final Widget button;

  /// Under the words.
  final List<Widget> more;

  @override
  Widget build(BuildContext context) => PageWithButton(
    title: title,
    top: top,
    centered: true,
    error: error,
    button: button,
    children: [
      if (icon case final icon?) ...[icon, const SizedBox(height: AppSizes.space5)],
      Semantics(
        liveRegion: true,
        child: Text(headline, style: AppText.title, textAlign: TextAlign.center),
      ),
      const SizedBox(height: AppSizes.space3),
      if (words case final words?)
        Text(
          words,
          style: AppText.body.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      ...more,
    ],
  );
}
