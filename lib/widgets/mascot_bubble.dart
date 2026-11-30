import 'package:flutter/material.dart';

import '../theme/app_radius.dart';
import '../theme/design_tokens.dart';

/// Maskot ramah RigCraft: robot kecil bulat dengan antena.
///
/// Digambar dengan [CustomPaint] supaya tidak bergantung berkas aset/Lottie.
/// Bila nanti ada animasi Lottie, cukup ganti isi [MaskotRigCraft].
class MaskotRigCraft extends StatelessWidget {
  const MaskotRigCraft({super.key, this.ukuran = 56, this.warnaMuka});

  final double ukuran;
  final Color? warnaMuka;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ukuran,
      height: ukuran,
      child: CustomPaint(painter: _WajahMaskot(warnaMuka: warnaMuka)),
    );
  }
}

class _WajahMaskot extends CustomPainter {
  _WajahMaskot({this.warnaMuka});

  final Color? warnaMuka;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final tengah = Offset(s / 2, s / 2);
    final muka = warnaMuka ?? Colors.white;

    // Antena
    final kabel = Paint()
      ..color = muka.withValues(alpha: 0.9)
      ..strokeWidth = s * 0.045
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(s * 0.5, s * 0.20),
      Offset(s * 0.5, s * 0.06),
      kabel,
    );
    canvas.drawCircle(
      Offset(s * 0.5, s * 0.055),
      s * 0.055,
      Paint()..color = RgColors.brand,
    );

    // Kepala
    final kepala = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: tengah.translate(0, s * 0.06),
        width: s * 0.78,
        height: s * 0.66,
      ),
      Radius.circular(s * 0.26),
    );
    canvas.drawRRect(kepala, Paint()..color = muka);

    // Telinga
    canvas.drawCircle(
      Offset(s * 0.11, s * 0.56),
      s * 0.07,
      Paint()..color = muka,
    );
    canvas.drawCircle(
      Offset(s * 0.89, s * 0.56),
      s * 0.07,
      Paint()..color = muka,
    );

    // Mata
    final mata = Paint()..color = const Color(0xFF1E3A8A);
    canvas.drawCircle(Offset(s * 0.38, s * 0.52), s * 0.06, mata);
    canvas.drawCircle(Offset(s * 0.62, s * 0.52), s * 0.06, mata);

    // Senyum
    final senyum = Paint()
      ..color = const Color(0xFF1E3A8A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.045
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(s * 0.5, s * 0.62),
        width: s * 0.30,
        height: s * 0.24,
      ),
      0.15,
      2.84,
      false,
      senyum,
    );

    // Pipi merona
    final pipi = Paint()..color = RgColors.brand.withValues(alpha: 0.45);
    canvas.drawCircle(Offset(s * 0.27, s * 0.63), s * 0.05, pipi);
    canvas.drawCircle(Offset(s * 0.73, s * 0.63), s * 0.05, pipi);
  }

  @override
  bool shouldRepaint(covariant _WajahMaskot old) => old.warnaMuka != warnaMuka;
}

/// Maskot + gelembung ucapan. Teks berubah mengikuti keadaan rakitan.
class MascotBubble extends StatelessWidget {
  const MascotBubble({
    super.key,
    required this.pesan,
    this.ukuranMaskot = 52,
    this.warnaGelembung,
    this.warnaTeks,
    this.latarMaskot,
    this.pakaiAvatar = true,
  });

  final String pesan;
  final double ukuranMaskot;
  final Color? warnaGelembung;
  final Color? warnaTeks;
  final Color? latarMaskot;

  /// Bila false, hanya gelembung ucapan yang tampil (maskot di sisi lain kartu).
  final bool pakaiAvatar;

  @override
  Widget build(BuildContext context) {
    final gelembung = warnaGelembung ?? Colors.white.withValues(alpha: 0.18);
    final teks = warnaTeks ?? Colors.white;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (pakaiAvatar) ...[
          Container(
            width: ukuranMaskot + 12,
            height: ukuranMaskot + 12,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: latarMaskot ?? Colors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: MaskotRigCraft(
              ukuran: ukuranMaskot,
              warnaMuka: latarMaskot == null ? Colors.white : null,
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: gelembung,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(AppRadius.sm),
                bottomLeft: Radius.circular(AppRadius.sm),
                bottomRight: Radius.circular(AppRadius.sm),
              ),
            ),
            child: Text(
              pesan,
              style: RgType.caption.copyWith(
                color: teks,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
