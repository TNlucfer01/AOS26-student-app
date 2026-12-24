// AOS26: a button that runs a command. While it runs, the button is off and
// shows a small spinner, and a screen reader still says its name.

import 'package:material_ui/material_ui.dart';

import 'settled_button.dart';

class CommandButton extends StatelessWidget {
  const CommandButton({
    required this.buttonKey,
    required this.label,
    required this.busy,
    required this.onPressed,
    this.outlined = false,
    this.settles = false,
  }) : super(key: null);

  final Key buttonKey;
  final String label;

  /// The command runs.
  final bool busy;

  /// Usually the command's `execute`; null turns the button off.
  final VoidCallback? onPressed;
  final bool outlined;

  /// It can't be undone, so the second tap of a double tap must not press it.
  final bool settles;

  @override
  Widget build(BuildContext context) =>
      settles ? SettledButton(builder: (settled) => _button(settled(_press))) : _button(_press);

  VoidCallback? get _press => busy ? null : onPressed;

  Widget _button(VoidCallback? press) {
    final child = busy ? _Busy(label) : Text(label);
    return outlined
        ? OutlinedButton(key: buttonKey, onPressed: press, child: child)
        : FilledButton(key: buttonKey, onPressed: press, child: child);
  }
}

class _Busy extends StatelessWidget {
  const _Busy(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        // The button's own letters, so it shows on every colour.
        color: DefaultTextStyle.of(context).style.color,
      ),
    ),
  );
}
