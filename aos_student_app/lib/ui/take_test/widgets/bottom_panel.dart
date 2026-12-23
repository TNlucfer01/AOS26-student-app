// AOS26: a panel over the open sum (S-3, S-7, T-8). It is part of the page, not
// a separate sheet, so its timer runs on and it closes when the time is up.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';

class BottomPanel extends StatelessWidget {
  const BottomPanel({
    super.key,
    required this.title,
    required this.onClose,
    required this.body,
    required this.buttons,
  });

  final Widget title;

  /// A tap beside the panel.
  final VoidCallback onClose;

  /// Scrolls when it doesn't fit; the buttons stay in reach.
  final List<Widget> body;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => BlockSemantics(
    child: Stack(
      children: [
        ModalBarrier(color: AppColors.bgNavy.withValues(alpha: 0.55), onDismiss: onClose),
        Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            color: AppColors.bgSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSizes.radiusLarge)),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.space4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    title,
                    const SizedBox(height: AppSizes.space2),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: body,
                        ),
                      ),
                    ),
                    for (final button in buttons) ...[
                      const SizedBox(height: AppSizes.space3),
                      button,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
