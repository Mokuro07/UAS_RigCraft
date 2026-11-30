// RigCraft design tokens — lapisan alias.
//
// Nilai sesungguhnya ada di berkas tema terpisah (app_colors, app_radius,
// app_spacing, app_text_styles, app_shadows). Kelas `Rg*` di sini adalah nama
// lama yang masih dipakai 25 layar, supaya seluruh aplikasi ikut design system.
//
// Warna di sini **dinamis**: [RgColors.gelap] diubah oleh ThemeProvider saat
// pengguna mengganti mode, sehingga widget lama ikut berganti tanpa disentuh.

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_fonts.dart';
import 'app_radius.dart';
import 'app_shadows.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

/// Warna berperan. Semua getter membaca [gelap] sehingga mode terang/gelap
/// berlaku menyeluruh, termasuk pada widget yang menulis `RgColors.x` langsung.
abstract final class RgColors {
  /// Diatur ThemeProvider. `false` = terang (bawaan), `true` = gelap.
  static bool gelap = false;

  // Permukaan
  static Color get bg =>
      gelap ? AppColorsDark.background : AppColorsLight.background;
  static Color get surface =>
      gelap ? AppColorsDark.surface : AppColorsLight.surface;
  static Color get surfaceRaised =>
      gelap ? AppColorsDark.surfaceMuted : AppColorsLight.surfaceMuted;
  static Color get paper => gelap ? AppColorsDark.paper : AppColorsLight.paper;

  // Garis
  static Color get border =>
      gelap ? AppColorsDark.border : AppColorsLight.border;
  static Color get borderStrong =>
      gelap ? AppColorsDark.borderStrong : AppColorsLight.borderStrong;

  // Teks
  static Color get textPrimary =>
      gelap ? AppColorsDark.textPrimary : AppColorsLight.textPrimary;
  static Color get textSecondary =>
      gelap ? AppColorsDark.textSecondary : AppColorsLight.textSecondary;
  static Color get textDisabled =>
      gelap ? AppColorsDark.textDisabled : AppColorsLight.textDisabled;

  // Aksen (biru)
  static Color get accent =>
      gelap ? AppColorsDark.primary : AppColorsLight.primary;
  static Color get accentPressed =>
      gelap ? AppColorsDark.primaryStrong : AppColorsLight.primaryStrong;
  static Color get primaryStrong =>
      gelap ? AppColorsDark.primaryStrong : AppColorsLight.primaryStrong;
  static Color get onAccent =>
      gelap ? AppColorsDark.onPrimary : AppColorsLight.onPrimary;

  // Orange identitas
  static Color get brand => gelap ? AppColorsDark.brand : AppColorsLight.brand;
  static Color get brandDeep =>
      gelap ? AppColorsDark.brandDeep : AppColorsLight.brandDeep;
  static Color get brandSoft =>
      gelap ? AppColorsDark.brandSoft : AppColorsLight.brandSoft;
  static Color get onBrand =>
      gelap ? AppColorsDark.onBrand : AppColorsLight.onBrand;
  static Color get accentViolet =>
      gelap ? AppColorsDark.accentAlt : AppColorsLight.accentAlt;

  // Status (cocok = biru, peringatan = orange, error = merah)
  static Color get success =>
      gelap ? AppColorsDark.success : AppColorsLight.success;
  static Color get warning =>
      gelap ? AppColorsDark.warning : AppColorsLight.warning;
  static Color get danger =>
      gelap ? AppColorsDark.danger : AppColorsLight.danger;

  // Gradien
  static List<Color> get gradientPrimary =>
      gelap ? AppColorsDark.gradientPrimary : AppColorsLight.gradientPrimary;
  static List<Color> get gradientBrand =>
      gelap ? AppColorsDark.gradientBrand : AppColorsLight.gradientBrand;

  // Lain-lain
  static Color get focusRing =>
      gelap ? AppColorsDark.focusRing : AppColorsLight.focusRing;
  static Color get scrim => gelap ? AppColorsDark.scrim : AppColorsLight.scrim;
  static Color get ripple =>
      gelap ? AppColorsDark.ripple : AppColorsLight.ripple;
  static Color get pressedNeutral =>
      gelap ? AppColorsDark.pressedNeutral : AppColorsLight.pressedNeutral;

  // Tint status untuk latar strip/badge
  static Color get successTint =>
      gelap ? AppColorsDark.successSoft : AppColorsLight.successSoft;
  static Color get warningTint =>
      gelap ? AppColorsDark.warningSoft : AppColorsLight.warningSoft;
  static Color get dangerTint =>
      gelap ? AppColorsDark.dangerSoft : AppColorsLight.dangerSoft;
  static Color get accentTint =>
      gelap ? AppColorsDark.primarySoft : AppColorsLight.primarySoft;
  static Color get brandTint =>
      gelap ? AppColorsDark.brandSoft : AppColorsLight.brandSoft;

  /// Latar ikon kategori: satu tint biru; versi gelap memakai tint navy.
  static (Color, Color) kategori(String jenis) => gelap
      ? (const Color(0xFF1C1533), AppPalette.blue400)
      : AppPalette.kategori[jenis] ?? AppPalette.kategoriTint;
}

/// Jarak — langkah 4. Gutter layar selalu [s4].
abstract final class RgSpace {
  static const double s1 = AppSpacing.xs;
  static const double s2 = AppSpacing.sm;
  static const double s3 = AppSpacing.md;
  static const double s4 = AppSpacing.lg;
  static const double s5 = AppSpacing.xl;
  static const double s6 = AppSpacing.xxl;
  static const double s7 = AppSpacing.xxxl;

  static const double gutter = AppSpacing.gutter;
  static const double cardPadding = AppSpacing.cardPadding;
  static const double sectionGap = AppSpacing.sectionGap;
}

/// Radius — sudut besar.
abstract final class RgRadius {
  static const double xs = AppRadius.xs;
  static const double sm = AppRadius.sm;
  static const double md = AppRadius.md;
  static const double lg = AppRadius.lg;
  static const double xl = AppRadius.xl;
  static const double pill = AppRadius.pill;
}

/// Ukuran tetap & target sentuh.
abstract final class RgSize {
  static const double touchMin = 48;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 32;

  static const double appBar = 64;
  static const double navBar = 68;
  static const double buttonHeight = 52;
  static const double fieldHeight = 52;
  static const double chipHeight = 36;
  static const double listRow = 64;
  static const double componentCardMin = 96;
  static const double photoPlate = 72;
  static const double photoPlateSmall = 40;
  static const double statusBarEdge = 3;
  static const double hairline = 1;
  static const double focusWidth = 2;
  static const double maxContentWidth = 520;
}

/// Durasi & kurva. Hormati MediaQuery.disableAnimations.
abstract final class RgDur {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration base = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 320);

  /// Keluar = 70 % dari masuk.
  static const Duration exit = Duration(milliseconds: 175);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;
  static const Curve press = Curves.easeOut;
}

/// Bayangan berlapis lembut.
abstract final class RgShadow {
  static const List<BoxShadow> card = AppShadows.card;
  static const List<BoxShadow> raised = AppShadows.raised;
  static const List<BoxShadow> nav = AppShadows.nav;
  static const List<BoxShadow> glowBrand = AppShadows.glowBrand;
  static const List<BoxShadow> glowPrimary = AppShadows.glowPrimary;

  static const List<BoxShadow> sheet = AppShadows.raised;
  static const List<BoxShadow> dialog = AppShadows.raised;
}

/// Tipografi. Angka selalu tabel; warna mengikuti mode aktif.
abstract final class RgType {
  static const String sans = AppFonts.heading;
  static const String mono = AppFonts.mono;
  static const List<String> sansFallback = AppFonts.fallback;
  static const List<String> monoFallback = AppFonts.fallback;

  static TextStyle get display =>
      AppTextStyles.display.copyWith(color: RgColors.textPrimary);
  static TextStyle get title =>
      AppTextStyles.title.copyWith(color: RgColors.textPrimary);
  static TextStyle get subtitle =>
      AppTextStyles.subtitle.copyWith(color: RgColors.textPrimary);
  static TextStyle get body =>
      AppTextStyles.body.copyWith(color: RgColors.textPrimary);
  static TextStyle get bodyMedium =>
      AppTextStyles.bodyMedium.copyWith(color: RgColors.textPrimary);
  static TextStyle get label =>
      AppTextStyles.label.copyWith(color: RgColors.textPrimary);
  static TextStyle get caption =>
      AppTextStyles.caption.copyWith(color: RgColors.textSecondary);
  static TextStyle get overline =>
      AppTextStyles.overline.copyWith(color: RgColors.textSecondary);
  static TextStyle get numeric =>
      AppTextStyles.numeric.copyWith(color: RgColors.textPrimary);
  static TextStyle get numericLg =>
      AppTextStyles.numericLg.copyWith(color: RgColors.textPrimary);
  static TextStyle get micro =>
      AppTextStyles.micro.copyWith(color: RgColors.textSecondary);
}
