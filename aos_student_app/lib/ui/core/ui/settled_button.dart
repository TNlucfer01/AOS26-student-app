// AOS26: for a button that can't be undone. The second tap of a double tap lands
// on whatever took the first button's place, so this one ignores taps for a
// moment after it appears.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Give it a [key] that changes when the button means something new, such as
/// Skip on the next sum.
class SettledButton extends StatefulWidget {
  const SettledButton({super.key, required this.builder});

  /// How long it ignores taps.
  static const settles = Duration(milliseconds: 400);

  /// Builds the button. Its onPressed goes through `settled`.
  final Widget Function(VoidCallback? Function(VoidCallback? onPressed) settled) builder;

  @override
  State<SettledButton> createState() => _SettledButtonState();
}

class _SettledButtonState extends State<SettledButton> {
  final _justAppeared = Timer(SettledButton.settles, () {});

  @override
  void dispose() {
    _justAppeared.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(
    (onPressed) => onPressed == null
        ? null
        : () {
            if (!_justAppeared.isActive) onPressed();
          },
  );
}
