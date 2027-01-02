// AOS26: the ONE theme for the Student app (SD-13), in ui/core/themes as in
// Flutter's Compass sample layout. It turns the design tokens in tokens.dart
// into Material's ThemeData. Inter font, light theme only (D-45), 8 px
// corners, 56 px tall buttons.
//
// Screens use AppColors roles, AppText styles and Theme.of(context), never
// raw colours or font sizes, so a brand change is one edit in tokens.dart
// (D-42, D-43).

import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

export 'tokens.dart';

abstract final class AppTheme {
  static final _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSizes.radius),
  );
  static const _buttonSize = Size.fromHeight(AppSizes.buttonHeight);

  /// A filled button next to a stronger one.
  static final softButton = FilledButton.styleFrom(
    backgroundColor: AppColors.bgBrandMuted,
    foregroundColor: AppColors.textBrandStrong,
  );

  /// For the exam that is open now.
  static final accentButton = FilledButton.styleFrom(
    backgroundColor: AppColors.bgAccent,
    foregroundColor: AppColors.textOnAccent,
  );

  /// An outlined button in red: Log out.
  static final dangerButton = OutlinedButton.styleFrom(
    foregroundColor: AppColors.textDanger,
    backgroundColor: AppColors.bgSurface,
  );

  /// The only theme: light (D-45).
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.bgBrand,
      onPrimary: AppColors.textOnBrand,
      primaryContainer: AppColors.bgBrandMuted,
      onPrimaryContainer: AppColors.bgNavy,
      secondary: AppColors.bgNavy,
      onSecondary: AppColors.textOnBrand,
      tertiary: AppColors.bgAccent,
      onTertiary: AppColors.textPrimary,
      error: AppColors.textDanger,
      onError: AppColors.textOnBrand,
      errorContainer: AppColors.bgDangerSubtle,
      onErrorContainer: AppColors.textDangerStrong,
      surface: AppColors.bgSurface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.borderDefault,
      outlineVariant: AppColors.borderSubtle,
    );

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.radius),
      borderSide: const BorderSide(color: AppColors.borderInput),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      fontFamily: AppText.fontFamily,
      scaffoldBackgroundColor: AppColors.bgPage,
      dividerTheme: const DividerThemeData(color: AppColors.borderSubtle, thickness: 1, space: 1),
      // Calmer lists (owner review, 21 Dec 2026): every list row gets the same
      // clear padding and text styles, so no screen looks crowded.
      // The title's colour is set here: AppText.label has none, and a list
      // row's title with no colour drew white on white on phones.
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.space4),
        minVerticalPadding: AppSizes.space3,
        titleTextStyle: AppText.label.copyWith(color: AppColors.textPrimary),
        subtitleTextStyle: AppText.secondary,
        iconColor: AppColors.textSecondary,
      ),
      // Filter chips: outlines that fill with light blue when chosen (T-12).
      chipTheme: ChipThemeData(
        color: WidgetStateColor.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? AppColors.bgBrandMuted : AppColors.bgSurface,
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? AppColors.bgBrand
                : AppColors.borderDefault,
          ),
        ),
        shape: const StadiumBorder(),
        labelStyle: AppText.body,
        secondaryLabelStyle: AppText.label.copyWith(color: AppColors.textBrandStrong),
        showCheckmark: false,
      ),
      // Page headers are royal blue with white title and icons (Bright
      // Markitech).
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bgBrand,
        foregroundColor: AppColors.textOnBrand,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppText.heading.copyWith(color: AppColors.textOnBrand),
        iconTheme: const IconThemeData(color: AppColors.textOnBrand),
        actionsIconTheme: const IconThemeData(color: AppColors.textOnBrand),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.bgBrand,
          foregroundColor: AppColors.textOnBrand,
          disabledBackgroundColor: AppColors.bgDisabled,
          disabledForegroundColor: AppColors.textDisabled,
          minimumSize: _buttonSize,
          shape: _shape,
          textStyle: AppText.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textBrand,
          disabledForegroundColor: AppColors.textDisabled,
          minimumSize: _buttonSize,
          shape: _shape,
          side: const BorderSide(color: AppColors.borderDefault),
          textStyle: AppText.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textBrand,
          disabledForegroundColor: AppColors.textDisabled,
          minimumSize: const Size(0, AppSizes.buttonHeight),
          shape: _shape,
          textStyle: AppText.button,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgSurface,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.bgBrand, width: 2),
        ),
        errorBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.textDanger)),
        focusedErrorBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.textDanger, width: 2),
        ),
        labelStyle: AppText.secondary,
        errorStyle: AppText.error,
      ),
      // Dialogs and sheets are white, as in the design, never tinted purple.
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.bgSurface,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.bgSurface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: AppColors.bgSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.bgSurface,
        indicatorColor: AppColors.bgBrandMuted,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? AppColors.bgBrand : AppColors.textMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: AppText.fontFamily,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? AppColors.bgBrand : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
