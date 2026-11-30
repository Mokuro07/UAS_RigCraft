import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import 'pressable.dart';

/// Judul bagian: tebal, dengan aksi opsional ("Lihat semua →") berwarna
/// aksen. Menggantikan judul huruf besar rata tengah pada desain lama.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.judul,
    this.subjudul,
    this.aksi,
    this.onAksi,
    this.ikonAksi,
  });

  final String judul;
  final String? subjudul;
  final String? aksi;
  final VoidCallback? onAksi;
  final IconData? ikonAksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: RgSpace.s3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(judul, style: RgType.title.copyWith(fontSize: 19)),
                if (subjudul != null) ...[
                  const SizedBox(height: 2),
                  Text(subjudul!, style: RgType.caption),
                ],
              ],
            ),
          ),
          if (aksi != null && onAksi != null)
            Pressable(
              onTap: onAksi,
              scale: 0.94,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      aksi!,
                      style: RgType.label.copyWith(color: RgColors.accent),
                    ),
                    if (ikonAksi != null) ...[
                      const SizedBox(width: 2),
                      Icon(ikonAksi, size: 18, color: RgColors.accent),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
