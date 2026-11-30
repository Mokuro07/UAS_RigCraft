import 'package:flutter/material.dart';

import '../theme/app_radius.dart';
import '../theme/design_tokens.dart';

/// Pil kecil: label + ikon opsional di dalam kapsul. Dipakai untuk jumlah
/// item, penanda status, dan sorotan nilai.
class PillBadge extends StatelessWidget {
  const PillBadge({
    super.key,
    required this.label,
    this.ikon,
    this.warna,
    this.latar,
    this.ikonUkuran = 14,
    this.ukuranHuruf = 12,
    this.padat = false,
  });

  final String label;
  final IconData? ikon;

  /// Null = memakai warna brand (orange).
  final Color? warna;
  final Color? latar;
  final double ikonUkuran;
  final double ukuranHuruf;

  /// Padat = latar warna penuh, teks putih (untuk lencana di atas gradien).
  final bool padat;

  @override
  Widget build(BuildContext context) {
    final c = warna ?? RgColors.brand;
    final belakang = latar ?? (padat ? c : c.withValues(alpha: 0.14));
    // Tint otomatis ikut tema gelap (teks terang), tetapi bila latar diberikan
    // eksplisit (mis. pil putih) teks tetap memakai warna aksen.
    final gelapOtomatis = RgColors.gelap && latar == null;
    final depan = padat
        ? Colors.white
        : (gelapOtomatis ? RgColors.textPrimary : c);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: belakang,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikon != null) ...[
            Icon(ikon, size: ikonUkuran, color: depan),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: RgType.micro.copyWith(
              color: depan,
              fontWeight: FontWeight.w700,
              fontSize: ukuranHuruf,
            ),
          ),
        ],
      ),
    );
  }
}
