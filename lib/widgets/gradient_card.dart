import 'package:flutter/material.dart';

import '../theme/app_radius.dart' show AppRadius;
import '../theme/app_spacing.dart' show AppSpacing;
import '../theme/design_tokens.dart' show RgColors;

/// Kartu bergradien: kartu putih modern dengan sudut besar dan bayangan
/// berlapis lembut, atau push gradient berwarna (hero, aksi cepat).
class GradientCard extends StatelessWidget {
  const GradientCard({
    super.key,
    required this.child,
    this.gradien,
    this.warna,
    this.radius,
    this.padding,
    this.tinggiMinimum,
    this.border,
    this.bayangan,
    this.onTap,
  });

  final Widget child;

  /// Gradien latar (mis. `RgColors.gradientPrimary`). Bila null, [warna] dipakai.
  final List<Color>? gradien;
  final Color? warna;
  final double? radius;
  final EdgeInsetsGeometry? padding;
  final double? tinggiMinimum;
  final BoxBorder? border;
  final List<BoxShadow>? bayangan;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = radius ?? AppRadius.lg;
    final isi = Container(
      constraints: BoxConstraints(minHeight: tinggiMinimum ?? 0),
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: warna,
        gradient: gradien == null
            ? null
            : LinearGradient(
                colors: gradien!,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(r),
        // Di mode gelap permukaan kartu hanya sedikit lebih terang dari latar,
        // jadi beri garis rambut supaya batasnya terbaca.
        border:
            border ??
            (gradien == null && RgColors.gelap
                ? Border.all(color: RgColors.border)
                : null),
        boxShadow: bayangan,
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
    if (onTap == null) return isi;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(r),
        child: isi,
      ),
    );
  }
}
