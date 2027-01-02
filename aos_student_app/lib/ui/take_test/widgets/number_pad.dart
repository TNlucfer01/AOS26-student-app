// AOS26: the number pad on the screen, so the phone's keyboard never covers
// the sum. Level 8 also has a point key.

import 'package:material_ui/material_ui.dart';

import '../../core/themes/app_theme.dart';

class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.onKey,
    required this.onBackspace,
    required this.withPoint,
  });

  final ValueChanged<String> onKey;
  final VoidCallback onBackspace;
  final bool withPoint;

  @override
  Widget build(BuildContext context) {
    // 60 as drawn; less on a small phone, so the sum keeps its room, but never
    // too small for a finger (SD-28).
    final height = (MediaQuery.sizeOf(context).height * 0.071).clamp(44.0, 60.0);
    Widget key(String label) => _Key(
      key: Key('key-$label'),
      height: height,
      onPressed: () => onKey(label),
      child: Text(label, style: AppText.key, semanticsLabel: label == '.' ? 'point' : null),
    );

    final rows = [
      for (final row in const ['123', '456', '789'])
        [for (final digit in row.split('')) key(digit)],
      [
        withPoint ? key('.') : const SizedBox.shrink(),
        key('0'),
        _Key(
          key: const Key('key-backspace'),
          height: height,
          quiet: true,
          onPressed: onBackspace,
          child: const Icon(
            Icons.backspace_outlined,
            color: AppColors.textPrimary,
            semanticLabel: 'Delete',
          ),
        ),
      ],
    ];
    return Column(
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: AppSizes.space2),
          Row(
            children: [
              for (final (j, child) in row.indexed) ...[
                if (j > 0) const SizedBox(width: AppSizes.space2),
                Expanded(child: child),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    super.key,
    required this.height,
    required this.onPressed,
    required this.child,
    this.quiet = false,
  });

  final double height;
  final VoidCallback onPressed;
  final Widget child;
  final bool quiet;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Material(
      color: quiet ? AppColors.bgSubtle : AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius),
        side: quiet ? BorderSide.none : const BorderSide(color: AppColors.borderDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Center(child: child),
      ),
    ),
  );
}
