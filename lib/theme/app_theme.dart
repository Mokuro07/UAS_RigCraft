import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_fonts.dart';
import 'app_radius.dart';
import 'app_shadows.dart';
import 'design_tokens.dart';

/// Tema Material 3 RigCraft — "Friendly Tech Playground".
///
/// Dua tema dibangun dari token yang sama: terang (bawaan) dan gelap (navy).
/// Aturan visual: sudut besar ([AppRadius]), bayangan berlapis lembut
/// ([AppShadows]) menggantikan garis tepi, satu aksen biru + orange identitas,
/// dan angka selalu tabular.
///
/// [bangunTema] tetap tanpa argumen agar layar & uji lama tidak berubah.
ThemeData bangunTema({Brightness brightness = Brightness.light}) =>
    brightness == Brightness.dark ? bangunTemaGelap() : bangunTemaTerang();

ThemeData bangunTemaTerang() => _bangun(
  brightness: Brightness.light,
  skema: _skemaTerang,
  warna: _PeranTerang(),
);

ThemeData bangunTemaGelap() => _bangun(
  brightness: Brightness.dark,
  skema: _skemaGelap,
  warna: _PeranGelap(),
);

// ---------------------------------------------------------------------------
// Skema warna Material
// ---------------------------------------------------------------------------

const ColorScheme _skemaTerang = ColorScheme(
  brightness: Brightness.light,
  primary: AppColorsLight.primary,
  onPrimary: AppColorsLight.onPrimary,
  primaryContainer: AppColorsLight.primarySoft,
  onPrimaryContainer: AppPalette.blue900,
  secondary: AppColorsLight.brand,
  onSecondary: AppColorsLight.onBrand,
  secondaryContainer: AppColorsLight.brandSoft,
  onSecondaryContainer: AppPalette.orange600,
  tertiary: AppColorsLight.accentAlt,
  onTertiary: Colors.white,
  error: AppColorsLight.danger,
  onError: Colors.white,
  errorContainer: AppColorsLight.dangerSoft,
  onErrorContainer: AppColorsLight.danger,
  surface: AppColorsLight.surface,
  onSurface: AppColorsLight.textPrimary,
  surfaceContainerHighest: AppColorsLight.surfaceMuted,
  onSurfaceVariant: AppColorsLight.textSecondary,
  outline: AppColorsLight.borderStrong,
  outlineVariant: AppColorsLight.border,
  shadow: Color(0x1A0F172A),
  scrim: AppColorsLight.scrim,
  inverseSurface: AppPalette.navy900,
  onInverseSurface: Color(0xFFF1F5F9),
  inversePrimary: AppPalette.blue400,
);

const ColorScheme _skemaGelap = ColorScheme(
  brightness: Brightness.dark,
  primary: AppColorsDark.primary,
  onPrimary: AppColorsDark.onPrimary,
  primaryContainer: AppColorsDark.primarySoft,
  onPrimaryContainer: Color(0xFFDBEAFE),
  secondary: AppColorsDark.brand,
  onSecondary: AppColorsDark.onBrand,
  secondaryContainer: AppColorsDark.brandSoft,
  onSecondaryContainer: Color(0xFFFFD9BE),
  tertiary: AppColorsDark.accentAlt,
  onTertiary: AppColorsDark.background,
  error: AppColorsDark.danger,
  onError: AppColorsDark.background,
  errorContainer: AppColorsDark.dangerSoft,
  onErrorContainer: Color(0xFFFECACA),
  surface: AppColorsDark.surface,
  onSurface: AppColorsDark.textPrimary,
  surfaceContainerHighest: AppColorsDark.surfaceMuted,
  onSurfaceVariant: AppColorsDark.textSecondary,
  outline: AppColorsDark.borderStrong,
  outlineVariant: AppColorsDark.border,
  shadow: Color(0x66000000),
  scrim: AppColorsDark.scrim,
  inverseSurface: Color(0xFFEDE9F7),
  onInverseSurface: AppColorsDark.background,
  inversePrimary: AppPalette.blue700,
);

/// Warna berperan yang dipakai untuk membangun komponen tema.
class _PeranTerang implements _Peran {
  const _PeranTerang();
  @override
  Color get background => AppColorsLight.background;
  @override
  Color get surface => AppColorsLight.surface;
  @override
  Color get surfaceMuted => AppColorsLight.surfaceMuted;
  @override
  Color get border => AppColorsLight.border;
  @override
  Color get borderStrong => AppColorsLight.borderStrong;
  @override
  Color get textPrimary => AppColorsLight.textPrimary;
  @override
  Color get textSecondary => AppColorsLight.textSecondary;
  @override
  Color get primary => AppColorsLight.primary;
  @override
  Color get onPrimary => AppColorsLight.onPrimary;
  @override
  Color get danger => AppColorsLight.danger;
  @override
  Color get ripple => AppColorsLight.ripple;
  @override
  Color get pressed => AppColorsLight.pressedNeutral;
}

class _PeranGelap implements _Peran {
  const _PeranGelap();
  @override
  Color get background => AppColorsDark.background;
  @override
  Color get surface => AppColorsDark.surface;
  @override
  Color get surfaceMuted => AppColorsDark.surfaceMuted;
  @override
  Color get border => AppColorsDark.border;
  @override
  Color get borderStrong => AppColorsDark.borderStrong;
  @override
  Color get textPrimary => AppColorsDark.textPrimary;
  @override
  Color get textSecondary => AppColorsDark.textSecondary;
  @override
  Color get primary => AppColorsDark.primary;
  @override
  Color get onPrimary => AppColorsDark.onPrimary;
  @override
  Color get danger => AppColorsDark.danger;
  @override
  Color get ripple => AppColorsDark.ripple;
  @override
  Color get pressed => AppColorsDark.pressedNeutral;
}

abstract interface class _Peran {
  Color get background;
  Color get surface;
  Color get surfaceMuted;
  Color get border;
  Color get borderStrong;
  Color get textPrimary;
  Color get textSecondary;
  Color get primary;
  Color get onPrimary;
  Color get danger;
  Color get ripple;
  Color get pressed;
}

ThemeData _bangun({
  required Brightness brightness,
  required ColorScheme skema,
  required _Peran warna,
}) {
  OutlineInputBorder garis(Color c, double t) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.xs),
    borderSide: BorderSide(color: c, width: t),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: skema,
    scaffoldBackgroundColor: warna.background,
    canvasColor: warna.background,
    fontFamily: AppFonts.body,
    fontFamilyFallback: AppFonts.fallback,
    splashFactory: InkSparkle.splashFactory,
    splashColor: warna.ripple,
    highlightColor: warna.pressed,
    textTheme: TextTheme(
      headlineLarge: RgType.display,
      headlineSmall: RgType.title,
      titleMedium: RgType.subtitle,
      bodyLarge: RgType.body,
      bodyMedium: RgType.body,
      labelLarge: RgType.label,
      bodySmall: RgType.caption,
    ).apply(bodyColor: warna.textPrimary, displayColor: warna.textPrimary),
    appBarTheme: AppBarTheme(
      backgroundColor: warna.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: warna.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: RgSize.appBar,
      titleTextStyle: RgType.title,
      shape: const Border(), // tema baru tanpa garis bawah
    ),
    dividerTheme: DividerThemeData(color: warna.border, thickness: 1, space: 1),
    iconTheme: IconThemeData(color: warna.textSecondary, size: RgSize.iconLg),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: warna.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: RgType.caption,
      labelStyle: RgType.label,
      floatingLabelStyle: RgType.caption.copyWith(color: warna.primary),
      border: garis(warna.border, 1.5),
      enabledBorder: garis(warna.border, 1.5),
      focusedBorder: garis(warna.primary, 2),
      errorBorder: garis(warna.danger, 1.5),
      focusedErrorBorder: garis(warna.danger, 2),
      errorStyle: RgType.caption.copyWith(color: warna.danger),
      helperStyle: RgType.caption,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: warna.primary,
        foregroundColor: warna.onPrimary,
        disabledBackgroundColor: warna.surfaceMuted,
        disabledForegroundColor: warna.textSecondary,
        minimumSize: const Size(0, RgSize.buttonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        textStyle: RgType.label.copyWith(fontSize: 15, color: warna.onPrimary),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm - 2),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: warna.primary,
        backgroundColor: Colors.transparent,
        minimumSize: const Size(0, RgSize.buttonHeight),
        side: BorderSide(color: warna.borderStrong, width: 1.5),
        textStyle: RgType.label.copyWith(fontSize: 15, color: warna.primary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm - 2),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: warna.primary,
        minimumSize: const Size(0, RgSize.touchMin),
        textStyle: RgType.label.copyWith(color: warna.primary),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: warna.textPrimary,
        minimumSize: const Size(RgSize.touchMin, RgSize.touchMin),
        highlightColor: warna.pressed,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: brightness == Brightness.light
          ? AppPalette.navy900
          : AppColorsDark.surfaceMuted,
      contentTextStyle: RgType.label.copyWith(color: Colors.white),
      actionTextColor: AppPalette.blue400,
      behavior: SnackBarBehavior.floating,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xs + 2),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: warna.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      titleTextStyle: RgType.title,
      contentTextStyle: RgType.body,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: warna.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
      ),
    ),
    cardTheme: CardThemeData(
      color: warna.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: warna.primary,
      linearTrackColor: warna.surfaceMuted,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: warna.textSecondary,
      textColor: warna.textPrimary,
      minVerticalPadding: 12,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: warna.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColorsLight.primarySoft,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: brightness == Brightness.light
            ? AppPalette.navy900
            : AppColorsDark.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      textStyle: RgType.caption.copyWith(color: Colors.white),
    ),
  );
}

/// Bayangan standar kartu tema ini (untuk dipakai widget baru).
List<BoxShadow> get bayanganKartu => AppShadows.card;
