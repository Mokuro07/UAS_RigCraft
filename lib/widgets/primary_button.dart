import 'package:flutter/material.dart';

import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/design_tokens.dart';
import 'pressable.dart';

/// Tombol aksi utama: pil besar dengan latar gradien dan glow berwarna.
///
/// Dua ragam: [RagamCta.brand] (orange identitas) dan [RagamCta.primary]
/// (biru). Label memakai ukuran besar + tebal sehingga memenuhi kontras WCAG
/// AA untuk teks besar di atas warna gradien.
enum RagamCta { brand, primary }

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.ikon,
    this.ragam = RagamCta.brand,
    this.padat = true,
    this.tinggi,
    this.lebarPenuh = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? ikon;
  final RagamCta ragam;
  final bool padat;
  final double? tinggi;
  final bool lebarPenuh;

  @override
  Widget build(BuildContext context) {
    final mati = onPressed == null;
    final gradien = switch (ragam) {
      RagamCta.brand => const [
        Color(0xFFFF8A3D),
        Color(0xFFF2620B),
        Color(0xFFEA580C),
      ],
      RagamCta.primary => RgColors.gradientPrimary,
    };
    final glow = switch (ragam) {
      RagamCta.brand => AppShadows.glowBrand,
      RagamCta.primary => AppShadows.glowPrimary,
    };

    final isi = Container(
      height: tinggi ?? 54,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        gradient: mati
            ? null
            : LinearGradient(
                colors: gradien,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
        color: mati ? RgColors.surfaceRaised : null,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        boxShadow: mati ? null : glow,
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (ikon != null) ...[
              Icon(
                ikon,
                size: 20,
                color: mati ? RgColors.textDisabled : Colors.white,
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RgType.label.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: mati ? RgColors.textDisabled : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final tombol = Pressable(
      onTap: onPressed,
      scale: 0.97,
      haptic: !mati,
      child: isi,
    );
    return lebarPenuh
        ? SizedBox(width: double.infinity, child: tombol)
        : tombol;
  }
}
