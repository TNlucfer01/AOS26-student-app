// AOS26: a box to type in, with its name above it, a hint below it and what is
// wrong with it. A screen reader says the name and the hint with the box.

import 'package:material_ui/material_ui.dart';

import '../themes/app_theme.dart';

class LabelledBox extends StatelessWidget {
  const LabelledBox({
    super.key,
    required this.name,
    this.hint,
    this.error,
    this.wrong = false,
    required this.boxKey,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofillHints,
    this.textInputAction,
    this.end,
  });

  final String name;
  final String? hint;

  /// The words under the box, or null.
  final String? error;

  /// A red edge without words of its own.
  final bool wrong;

  final Key boxKey;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool obscureText;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool enableSuggestions;
  final List<String>? autofillHints;
  final TextInputAction? textInputAction;

  /// In the box, at the end.
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final edges = Theme.of(context).inputDecorationTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              name,
              style: AppText.secondary.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        Semantics(
          label: name,
          hint: hint,
          child: TextField(
            key: boxKey,
            controller: controller,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            obscureText: obscureText,
            textCapitalization: textCapitalization,
            autocorrect: autocorrect,
            enableSuggestions: enableSuggestions,
            autofillHints: autofillHints,
            textInputAction: textInputAction,
            decoration: InputDecoration(
              enabledBorder: wrong ? edges.errorBorder : null,
              focusedBorder: wrong ? edges.focusedErrorBorder : null,
              errorText: error,
              suffixIcon: end,
            ),
          ),
        ),
        if (hint case final hint?) ...[
          const SizedBox(height: AppSizes.space2),
          ExcludeSemantics(child: Text(hint, style: AppText.secondary)),
        ],
      ],
    );
  }
}
