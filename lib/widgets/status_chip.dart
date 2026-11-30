import 'package:flutter/material.dart';

import '../models/constraint_result.dart';
import '../theme/app_radius.dart';
import '../theme/design_tokens.dart';

/// Chip status pemeriksaan dalam bentuk pil berwarna.
///
/// Status selalu disertai ikon dan teks, jadi informasinya tetap terbaca
/// tanpa warna (WCAG 1.4.1).
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.status,
    this.judul,
    this.padat = true,
    this.warna,
    this.latar,
  });

  final CompatStatus status;

  /// Mengganti teks bawaan (mis. "Lolos pemeriksaan").
  final String? judul;

  /// Padat = latar warna penuh; soft = latar tipis (di dalam kartu putih).
  final bool padat;

  /// Menimpa warna bawaan status (mis. putih saat chip berada di atas gradien).
  final Color? warna;
  final Color? latar;

  ({Color warna, Color latar, IconData ikon, String label}) get _gaya =>
      switch (status) {
        CompatStatus.kompatibel => (
          warna: RgColors.success,
          latar: RgColors.successTint,
          ikon: Icons.check_circle,
          label: 'Lolos pemeriksaan',
        ),
        CompatStatus.terpilih => (
          warna: RgColors.accent,
          latar: RgColors.accentTint,
          ikon: Icons.radio_button_checked,
          label: 'Terpilih',
        ),
        CompatStatus.peringatan => (
          warna: RgColors.warning,
          latar: RgColors.warningTint,
          ikon: Icons.warning_amber_rounded,
          label: 'Perlu ditinjau',
        ),
        CompatStatus.tidakKompatibel => (
          warna: RgColors.danger,
          latar: RgColors.dangerTint,
          ikon: Icons.error_outline,
          label: 'Tidak cocok',
        ),
      };

  @override
  Widget build(BuildContext context) {
    final g = _gaya;
    final w = warna ?? g.warna;
    final teks = padat ? Colors.white : w;
    final back = padat ? w : (latar ?? g.latar);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: back,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(g.ikon, size: 16, color: teks),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              judul ?? g.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RgType.micro.copyWith(
                color: teks,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
