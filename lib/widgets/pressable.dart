import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/design_tokens.dart';

/// Pembungkus sentuh dengan umpan balik: mengecil ke 0.96 saat ditekan,
/// kembali dengan kurva lembut, plus getaran ringan. Dipakai semua kartu
/// dan tombol supaya terasa "hidup".
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
    this.haptic = true,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;
  final BorderRadius? borderRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _tekan = false;

  void _atur(bool v) {
    if (widget.onTap == null || _tekan == v) return;
    setState(() => _tekan = v);
  }

  @override
  Widget build(BuildContext context) {
    final mati = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Semantics(
      button: widget.onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _atur(true),
        onTapUp: (_) => _atur(false),
        onTapCancel: () => _atur(false),
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) HapticFeedback.lightImpact();
                widget.onTap!();
              },
        child: AnimatedScale(
          scale: _tekan && !mati ? widget.scale : 1,
          duration: RgDur.fast,
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}
