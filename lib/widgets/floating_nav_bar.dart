import 'package:flutter/material.dart';

import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/design_tokens.dart';
import 'pressable.dart';

/// Data satu butir navigasi bawah.
class NavItemData {
  const NavItemData({
    required this.label,
    required this.ikon,
    required this.ikonAktif,
  });

  final String label;
  final IconData ikon;
  final IconData ikonAktif;
}

/// Navigasi bawah melayang: kapsul putih dengan sudut besar dan bayangan
/// lembut. Butir aktif berupa pil biru berisi ikon + label; butir lain hanya
/// ikon abu-abu. Transisi 250 ms.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.item,
    required this.indeks,
    required this.onPilih,
  });

  final List<NavItemData> item;
  final int indeks;
  final ValueChanged<int> onPilih;

  @override
  Widget build(BuildContext context) {
    final bawah = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 10 + bawah),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: RgColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppShadows.nav,
        ),
        child: SizedBox(
          height: RgSize.navBar,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < item.length; i++)
                _Butir(
                  data: item[i],
                  aktif: i == indeks,
                  onTap: () => onPilih(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Butir extends StatelessWidget {
  const _Butir({required this.data, required this.aktif, required this.onTap});

  final NavItemData data;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: aktif,
      button: true,
      label: data.label,
      child: Pressable(
        onTap: onTap,
        scale: 0.93,
        child: AnimatedContainer(
          duration: RgDur.base,
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: aktif ? 16 : 14,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            gradient: aktif
                ? LinearGradient(
                    colors: RgColors.gradientPrimary,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                aktif ? data.ikonAktif : data.ikon,
                size: 22,
                color: aktif ? Colors.white : RgColors.textSecondary,
              ),
              if (aktif) ...[
                const SizedBox(width: 6),
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RgType.micro.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
