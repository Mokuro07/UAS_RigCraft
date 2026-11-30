import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_fonts.dart';

/// Tipografi RigCraft.
///
/// Judul memakai "Plus Jakarta Sans", isi memakai "Inter" (keduanya lewat
/// `google_fonts`, dimuat sekali di `main()`). Angka selalu memakai
/// [FontFeature.tabularFigures] supaya harga tidak bergeser saat berubah.
abstract final class AppTextStyles {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static const TextStyle display = TextStyle(
    fontFamily: AppFonts.heading,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 30,
    height: 36 / 30,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: AppColorsLight.textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontFamily: AppFonts.heading,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: AppColorsLight.textPrimary,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: AppFonts.heading,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColorsLight.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.body,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w400,
    color: AppColorsLight.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: AppFonts.body,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w500,
    color: AppColorsLight.textPrimary,
  );

  static const TextStyle label = TextStyle(
    fontFamily: AppFonts.body,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: AppColorsLight.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.body,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    color: AppColorsLight.textSecondary,
  );

  /// Penanda bagian / label kolom. Selalu UPPERCASE di sisi teks.
  static const TextStyle overline = TextStyle(
    fontFamily: AppFonts.body,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 11.5,
    height: 16 / 11.5,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: AppColorsLight.textSecondary,
  );

  static const TextStyle numeric = TextStyle(
    fontFamily: AppFonts.body,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w700,
    fontFeatures: _tabular,
    color: AppColorsLight.textPrimary,
  );

  static const TextStyle numericLg = TextStyle(
    fontFamily: AppFonts.heading,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.4,
    fontFeatures: _tabular,
    color: AppColorsLight.textPrimary,
  );

  static const TextStyle micro = TextStyle(
    fontFamily: AppFonts.body,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: AppColorsLight.textSecondary,
  );
}
