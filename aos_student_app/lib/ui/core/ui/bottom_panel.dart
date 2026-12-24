// AOS26: a panel over the page (S-3, S-7, T-8, U-2). It is part of the page, not
// a separate sheet, so a test's timer runs on and it closes when the time is up.

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';

class BottomPanel extends StatelessWidget {
  const BottomPanel({
    super.key,
    required this.title,
    this.titleEnd,
    required this.onClose,
    required this.body,
    required this.buttons,
  });

  /// A screen reader says it when the panel opens.
  final String title;

  /// Beside the title, such as the time left.
  final Widget? titleEnd;

  /// A tap beside the panel, or the phone's back button.
  final VoidCallback onClose;

  /// Scrolls when it doesn't fit; the buttons stay in reach.
  final List<Widget> body;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) onClose();
    },
    child: BlockSemantics(child: _panel()),
  );

  Widget _panel() => Stack(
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
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(title, style: AppText.title),
                        ),
                      ),
                      ?titleEnd,
                    ],
                  ),
                  const SizedBox(height: AppSizes.space2),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: body),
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
  );
}
