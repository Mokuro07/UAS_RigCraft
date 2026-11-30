import 'package:flutter/material.dart';

import '../models/pc_component.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/design_tokens.dart';
import 'pressable.dart';

/// Kartu kategori komponen: satu lapis latar pastel, ikon besar di tengah,
/// nama, dan jumlah item — tanpa kotak putih di belakang ikon.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.tipe,
    required this.jumlah,
    required this.onTap,
    required this.ikon,
  });

  final ComponentType tipe;
  final int jumlah;
  final VoidCallback onTap;
  final IconData ikon;

  @override
  Widget build(BuildContext context) {
    final (latar, aksen) = RgColors.kategori(tipe.name);
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: latar,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(ikon, size: 34, color: aksen),
            const SizedBox(height: 10),
            Text(
              tipe.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: RgType.label.copyWith(
                fontSize: 14,
                color: RgColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$jumlah item',
              style: RgType.micro.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: aksen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
