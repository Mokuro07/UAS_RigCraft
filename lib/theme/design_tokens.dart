// RigCraft design tokens — v2 "buku katalog".
// Tempel sebagai lib/utils/design_tokens.dart. Tanpa dependensi luar.
// Semua nilai mengikuti DESIGN.md; jangan menambah warna/ukuran di luar berkas ini.
//
// Font wajib di-bundle di pubspec.yaml:
//   fonts:
//     - family: IBMPlexSans
//       fonts: [{asset: assets/fonts/IBMPlexSans-Regular.ttf, weight: 400},
//               {asset: assets/fonts/IBMPlexSans-Medium.ttf,  weight: 500},
//               {asset: assets/fonts/IBMPlexSans-SemiBold.ttf, weight: 600}]
//     - family: JetBrainsMono
//       fonts: [{asset: assets/fonts/JetBrainsMono-Regular.ttf, weight: 400},
//               {asset: assets/fonts/JetBrainsMono-Medium.ttf,  weight: 500},
//               {asset: assets/fonts/JetBrainsMono-Bold.ttf,    weight: 700}]

import 'package:flutter/material.dart';

/// Warna. Rasio kontras terukur ada di DESIGN.md §3.1.
abstract final class RgColors {
  // Permukaan
  static const Color bg = Color(0xFF1A1815);
  static const Color surface = Color(0xFF22201C);
  static const Color surfaceRaised = Color(0xFF2B2823);
  static const Color paper = Color(0xFFEFEAE0);

  // Garis
  static const Color border = Color(0xFF3E3A33); // pemisah dekoratif
  static const Color borderStrong = Color(0xFF847C6E); // batas kontrol, 3.94:1

  // Teks
  static const Color textPrimary = Color(0xFFF3EFE6); // 15.44:1 di bg
  static const Color textSecondary = Color(0xFF9A9285); // 5.28:1 di surface
  static const Color textDisabled = Color(0xFF6A635A);

  // Aksen (tembaga)
  static const Color accent = Color(0xFFE2703A); // 5.12:1 di surface
  static const Color accentPressed = Color(0xFFC85F2C);
  static const Color onAccent = Color(0xFF1A1815); // 5.58:1 di atas accent

  // Status
  static const Color success = Color(0xFF5FCB84); // 8.02:1
  static const Color warning = Color(0xFFE9B949); // 8.91:1
  static const Color danger = Color(0xFFF2705F); // 5.62:1

  // Lain-lain
  static const Color focusRing = accent;
  static const Color scrim = Color(0x9E000000); // 62 %
  static const Color ripple = Color(0x1AE2703A);
  static const Color pressedNeutral = Color(0x14F3EFE6);

  /// Tint status 14 % di atas [surface] untuk latar strip/badge.
  static const Color successTint = Color(0xFF2B382B);
  static const Color warningTint = Color(0xFF3E3522);
  static const Color dangerTint = Color(0xFF3F2B25);
  static const Color accentTint = Color(0xFF3D2B20);
}

/// Jarak — kelipatan 4. Gutter layar selalu [s4].
abstract final class RgSpace {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 24;
  static const double s6 = 32;
  static const double s7 = 48;

  static const double gutter = s4;
  static const double cardPadding = s3;
  static const double sectionGap = s5;
}

/// Radius. Tidak ada nilai > 12 pada elemen persegi.
abstract final class RgRadius {
  static const double xs = 3; // chip, input, badge
  static const double sm = 6; // kartu, tombol, pelat foto
  static const double md = 10; // sheet, dialog
  static const double pill = 999; // hanya titik status & avatar
}

/// Ukuran tetap & target sentuh.
abstract final class RgSize {
  static const double touchMin = 48; // Android 48dp (>= 44pt)
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 32;

  static const double appBar = 56;
  static const double navBar = 64;
  static const double buttonHeight = 48;
  static const double fieldHeight = 48;
  static const double chipHeight = 36;
  static const double listRow = 64;
  static const double componentCardMin = 96;
  static const double photoPlate = 72;
  static const double photoPlateSmall = 40;
  static const double statusBarEdge = 3;
  static const double hairline = 1;
  static const double focusWidth = 2;
  static const double maxContentWidth = 480;
}

/// Durasi & kurva. Hormati MediaQuery.disableAnimations → Duration.zero.
abstract final class RgDur {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration base = Duration(milliseconds: 180);
  static const Duration slow = Duration(milliseconds: 260);

  /// Keluar = 70 % dari masuk.
  static const Duration exit = Duration(milliseconds: 130);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exitCurve = Curves.easeInCubic;
  static const Curve press = Curves.easeOut;
}

/// Bayangan. Kartu/tombol/nav TIDAK memakai bayangan.
abstract final class RgShadow {
  static const List<BoxShadow> sheet = [
    BoxShadow(color: Color(0x80000000), offset: Offset(0, -8), blurRadius: 24),
  ];

  static const List<BoxShadow> dialog = [
    BoxShadow(color: Color(0x8C000000), offset: Offset(0, 16), blurRadius: 40),
  ];
}

/// Tipografi. Angka selalu mono + tabular.
abstract final class RgType {
  static const String sans = 'IBMPlexSans';
  static const String mono = 'JetBrainsMono';
  static const List<String> sansFallback = ['Roboto', 'sans-serif'];
  static const List<String> monoFallback = ['monospace'];

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static const TextStyle display = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: sansFallback,
    fontSize: 32,
    height: 38 / 32,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.8,
    color: RgColors.textPrimary,
  );

  static const TextStyle title = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: sansFallback,
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    color: RgColors.textPrimary,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: sansFallback,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: RgColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: sansFallback,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    color: RgColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: sansFallback,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w500,
    color: RgColors.textPrimary,
  );

  static const TextStyle label = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: sansFallback,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    color: RgColors.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: sansFallback,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    color: RgColors.textSecondary,
  );

  /// Penanda bagian / label kolom. Selalu UPPERCASE di sisi teks.
  static const TextStyle overline = TextStyle(
    fontFamily: mono,
    fontFamilyFallback: monoFallback,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.6,
    color: RgColors.textSecondary,
  );

  static const TextStyle numeric = TextStyle(
    fontFamily: mono,
    fontFamilyFallback: monoFallback,
    fontSize: 16,
    height: 20 / 16,
    fontWeight: FontWeight.w500,
    fontFeatures: _tabular,
    color: RgColors.textPrimary,
  );

  static const TextStyle numericLg = TextStyle(
    fontFamily: mono,
    fontFamilyFallback: monoFallback,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    fontFeatures: _tabular,
    color: RgColors.textPrimary,
  );

  static const TextStyle micro = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: sansFallback,
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    color: RgColors.textSecondary,
  );
}
