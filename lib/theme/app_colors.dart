import 'package:flutter/material.dart';

/// Palet tunggal RigCraft — tema "Friendly Tech Playground".
///
/// Aturan: tidak ada nilai `Color(0x...)` yang ditulis langsung di widget.
/// Semua warna diambil dari sini, biasanya lewat alias [RgColors] pada
/// `design_tokens.dart` (tema terang = bawaan aplikasi).
///
/// Rasio kontras terhadap latar terang dihitung pada tingkat WCAG:
///   textPrimary/bg 16.8 · textSecondary/bg 4.5 · primary/bg 4.9
///   success 5.5 · warning 5.0 · danger 4.8 · putih/primary 3.7 (teks besar)
abstract final class AppPalette {
  // ---- keluarga dasar (dipakai gradien & aksen)
  static const Color blue400 = Color(0xFF60A5FA);
  static const Color blue500 = Color(0xFF3B82F6);
  static const Color blue600 = Color(0xFF2563EB);
  static const Color blue700 = Color(0xFF1D4ED8);
  static const Color blue900 = Color(0xFF1E3A8A);

  static const Color violet500 = Color(0xFF8B5CF6);
  static const Color violet600 = Color(0xFF7C3AED);

  static const Color orange400 = Color(0xFFFF9A56);
  static const Color orange500 = Color(0xFFFF7A2F);
  static const Color orange600 = Color(0xFFEA580C);

  static const Color navy900 = Color(0xFF0F172A);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate200 = Color(0xFFE4EAF6);

  /// Semua kategori memakai satu tint biru — palet maksimal tiga warna
  /// (biru, orange, netral). Ikon tetap dibedakan bentuknya.
  static const (Color, Color) kategoriTint = (
    Color(0xFFEAF1FE),
    AppPalette.blue600,
  );

  /// Warna pastel per jenis komponen: (latar, teks/ikon).
  static const Map<String, (Color, Color)> kategori = {
    'casing': kategoriTint,
    'cpu': kategoriTint,
    'motherboard': kategoriTint,
    'gpu': kategoriTint,
    'cooler': kategoriTint,
    'ram': kategoriTint,
    'storage': kategoriTint,
    'psu': kategoriTint,
  };
}

/// Warna berperan untuk tema terang (bawaan).
abstract final class AppColorsLight {
  static const Color background = Color(0xFFF5F8FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEDF2FF);
  static const Color border = Color(0xFFE4EAF6);
  static const Color borderStrong = Color(0xFFC9D6EE);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textDisabled = Color(0xFF94A3B8);

  static const Color primary = Color(0xFF2563EB);
  static const Color primaryStrong = Color(0xFF1D4ED8);
  static const Color primarySoft = Color(0xFFDBEAFE);
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Orange RigCraft — identitas, dipakai untuk CTA dan sorotan hangat.
  static const Color brand = Color(0xFFFF7A2F);
  static const Color brandDeep = Color(0xFFEA580C);
  static const Color brandSoft = Color(0xFFFFEDD5);
  static const Color onBrand = Color(0xFFFFFFFF);

  static const Color accentAlt = AppPalette.blue700;

  // Status memakai palet yang sama: cocok = biru, peringatan = orange,
  // hanya error yang memakai merah. Tiga warna, sesuai permintaan.
  static const Color success = primary;
  static const Color successSoft = primarySoft;
  static const Color warning = brandDeep;
  static const Color warningSoft = brandSoft;
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEE2E2);

  /// Pelat foto komponen.
  static const Color paper = Color(0xFFFFFFFF);

  static const Color scrim = Color(0x66000000);
  static const Color ripple = Color(0x1A2563EB);
  static const Color pressedNeutral = Color(0x0F0F172A);
  static const Color focusRing = primary;

  static const List<Color> gradientPrimary = [
    AppPalette.blue600,
    AppPalette.blue700,
  ];
  static const List<Color> gradientBrand = [
    AppPalette.orange500,
    AppPalette.orange600,
  ];
}

/// Warna berperan untuk tema gelap — navy, bukan hitam kecokelatan.
abstract final class AppColorsDark {
  // Hitam keunguan (violet-tinted), bukan navy terang.
  static const Color background = Color(0xFF0A0612);
  static const Color surface = Color(0xFF151020);
  static const Color surfaceMuted = Color(0xFF1E1630);
  static const Color border = Color(0xFF2C2440);
  static const Color borderStrong = Color(0xFF3D3355);

  static const Color textPrimary = Color(0xFFEDE9F7);
  static const Color textSecondary = Color(0xFFA79EC2);
  static const Color textDisabled = Color(0xFF6E6685);

  static const Color primary = Color(0xFF6E9AF8);
  static const Color primaryStrong = Color(0xFF4F7BF0);
  static const Color primarySoft = Color(0xFF1B2450);
  static const Color onPrimary = Color(0xFF0A0612);

  static const Color brand = Color(0xFFFF8A4C);
  static const Color brandDeep = Color(0xFFFF7028);
  static const Color brandSoft = Color(0xFF33200F);
  static const Color onBrand = Color(0xFF140A02);

  static const Color accentAlt = Color(0xFFB79CFF);

  static const Color success = primary;
  static const Color successSoft = primarySoft;
  static const Color warning = brand;
  static const Color warningSoft = brandSoft;
  static const Color danger = Color(0xFFF87171);
  static const Color dangerSoft = Color(0xFF3B1D22);

  static const Color paper = Color(0xFF1C1533);

  static const Color scrim = Color(0x99000000);
  static const Color ripple = Color(0x336E9AF8);
  static const Color pressedNeutral = Color(0x14EDE9F7);
  static const Color focusRing = primary;

  // Gradien gelap: biru tua → ungu tua, supaya blok besar tidak menyilaukan.
  static const List<Color> gradientPrimary = [
    Color(0xFF1E3A8A),
    Color(0xFF4C1D95),
  ];
  static const List<Color> gradientBrand = [
    Color(0xFF9A3412),
    Color(0xFFC2410C),
  ];
}
