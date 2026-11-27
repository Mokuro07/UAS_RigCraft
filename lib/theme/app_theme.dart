import 'package:flutter/material.dart';

import 'design_tokens.dart';

/// Tema Material 3 RigCraft, dibangun dari token [RgColors] dan [RgType].
///
/// Aturan yang mengikat seluruh layar: elevasi nol (pemisahan memakai garis
/// rambut 1 px), sudut 3-10 px, satu warna aksen (tembaga), dan angka selalu
/// memakai huruf mono tabular.
ThemeData bangunTema() {
  const skema = ColorScheme.dark(
    primary: RgColors.accent,
    onPrimary: RgColors.onAccent,
    secondary: RgColors.accent,
    onSecondary: RgColors.onAccent,
    surface: RgColors.surface,
    onSurface: RgColors.textPrimary,
    error: RgColors.danger,
    onError: RgColors.bg,
    outline: RgColors.borderStrong,
  );

  OutlineInputBorder garis(Color warna, double tebal) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(RgRadius.xs),
        borderSide: BorderSide(color: warna, width: tebal),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: skema,
    scaffoldBackgroundColor: RgColors.bg,
    fontFamily: RgType.sans,
    fontFamilyFallback: RgType.sansFallback,
    splashFactory: InkRipple.splashFactory,
    splashColor: RgColors.ripple,
    highlightColor: RgColors.pressedNeutral,
    textTheme: const TextTheme(
      headlineLarge: RgType.display,
      headlineSmall: RgType.title,
      titleMedium: RgType.subtitle,
      bodyLarge: RgType.body,
      bodyMedium: RgType.body,
      labelLarge: RgType.label,
      bodySmall: RgType.caption,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: RgColors.bg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: RgColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: RgSize.appBar,
      titleTextStyle: RgType.title,
      shape: Border(bottom: BorderSide(color: RgColors.border)),
    ),
    dividerTheme: const DividerThemeData(
      color: RgColors.border,
      thickness: 1,
      space: 1,
    ),
    iconTheme:
        const IconThemeData(color: RgColors.textSecondary, size: RgSize.iconLg),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: RgColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      hintStyle: RgType.caption,
      labelStyle: RgType.label,
      floatingLabelStyle: RgType.caption.copyWith(color: RgColors.accent),
      suffixStyle: RgType.numeric.copyWith(color: RgColors.textSecondary),
      prefixStyle: RgType.numeric.copyWith(color: RgColors.textSecondary),
      border: garis(RgColors.borderStrong, 1),
      enabledBorder: garis(RgColors.borderStrong, 1),
      focusedBorder: garis(RgColors.accent, 2),
      errorBorder: garis(RgColors.danger, 1.5),
      focusedErrorBorder: garis(RgColors.danger, 2),
      errorStyle: RgType.caption.copyWith(color: RgColors.danger),
      helperStyle: RgType.caption,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: RgColors.accent,
        foregroundColor: RgColors.onAccent,
        disabledBackgroundColor: RgColors.surfaceRaised,
        disabledForegroundColor: RgColors.textDisabled,
        minimumSize: const Size(0, RgSize.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        textStyle: RgType.label,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RgRadius.sm),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: RgColors.textPrimary,
        backgroundColor: Colors.transparent,
        minimumSize: const Size(0, RgSize.buttonHeight),
        side: const BorderSide(color: RgColors.borderStrong, width: 1.5),
        textStyle: RgType.label,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RgRadius.sm),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: RgColors.accent,
        minimumSize: const Size(0, RgSize.touchMin),
        textStyle: RgType.label,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: RgColors.textPrimary,
        minimumSize: const Size(RgSize.touchMin, RgSize.touchMin),
        highlightColor: RgColors.pressedNeutral,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: RgColors.surfaceRaised,
      contentTextStyle: RgType.label,
      actionTextColor: RgColors.accent,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RgRadius.sm),
        side: const BorderSide(color: RgColors.border),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: RgColors.surfaceRaised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(RgRadius.md)),
      titleTextStyle: RgType.title,
      contentTextStyle: RgType.body,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: RgColors.surfaceRaised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(RgRadius.md)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: RgColors.accent,
      linearTrackColor: RgColors.surfaceRaised,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: RgColors.textSecondary,
      textColor: RgColors.textPrimary,
      minVerticalPadding: 12,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: RgColors.surfaceRaised,
        borderRadius: BorderRadius.circular(RgRadius.xs),
        border: Border.all(color: RgColors.border),
      ),
      textStyle: RgType.caption.copyWith(color: RgColors.textPrimary),
    ),
  );
}
