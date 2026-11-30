import 'package:flutter/material.dart';

/// Bayangan berlapis lembut: dua lapis (dekat + jauh) dan tanpa garis tepi.
/// Dipakai menggantikan border tipis pada kartu, tombol, dan nav melayang.
abstract final class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0F1E3A8A),
      offset: Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -6,
    ),
    BoxShadow(
      color: Color(0x0A0F172A),
      offset: Offset(0, 2),
      blurRadius: 6,
      spreadRadius: -2,
    ),
  ];

  static const List<BoxShadow> raised = [
    BoxShadow(
      color: Color(0x1A1E3A8A),
      offset: Offset(0, 16),
      blurRadius: 32,
      spreadRadius: -8,
    ),
    BoxShadow(
      color: Color(0x0F0F172A),
      offset: Offset(0, 4),
      blurRadius: 10,
      spreadRadius: -3,
    ),
  ];

  static const List<BoxShadow> nav = [
    BoxShadow(
      color: Color(0x1F1E3A8A),
      offset: Offset(0, 12),
      blurRadius: 28,
      spreadRadius: -4,
    ),
  ];

  /// Glow berwarna untuk CTA orange.
  static const List<BoxShadow> glowBrand = [
    BoxShadow(
      color: Color(0x59FF7A2F),
      offset: Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -4,
    ),
  ];

  /// Glow berwarna untuk CTA biru.
  static const List<BoxShadow> glowPrimary = [
    BoxShadow(
      color: Color(0x4D2563EB),
      offset: Offset(0, 10),
      blurRadius: 24,
      spreadRadius: -4,
    ),
  ];
}
