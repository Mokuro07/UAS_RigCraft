import 'package:flutter/material.dart';

import '../models/constraint_result.dart';
import '../models/pc_component.dart';
import '../theme/design_tokens.dart';

/// Menampilkan alasan penolakan sebuah komponen (spesifikasi §8.5).
///
/// Setiap alasan menyebut kode aturan, kalimat sebab, angka yang bertentangan,
/// dan saran pengganti bila ada. Inilah janji utama produk: bukan sekadar
/// menolak, tetapi menjelaskan.
Future<void> tampilkanAlasan(
  BuildContext context, {
  required PcComponent komponen,
  required List<ConstraintReason> alasan,
  VoidCallback? onPakaiSaran,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: RgColors.scrim,
    builder: (ctx) => _SheetAlasan(
      komponen: komponen,
      alasan: alasan,
      onPakaiSaran: onPakaiSaran,
    ),
  );
}

class _SheetAlasan extends StatelessWidget {
  const _SheetAlasan({
    required this.komponen,
    required this.alasan,
    this.onPakaiSaran,
  });

  final PcComponent komponen;
  final List<ConstraintReason> alasan;
  final VoidCallback? onPakaiSaran;

  @override
  Widget build(BuildContext context) {
    final tinggi = MediaQuery.of(context).size.height;
    final adaSaran = alasan.any((a) => a.saran != null);
    return Container(
      constraints: BoxConstraints(maxHeight: tinggi * 0.85),
      decoration: BoxDecoration(
        color: RgColors.surfaceRaised,
        borderRadius: BorderRadius.vertical(top: Radius.circular(RgRadius.md)),
        border: Border(top: BorderSide(color: RgColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: RgColors.border,
                borderRadius: BorderRadius.circular(RgRadius.pill),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  RgSpace.s4,
                  RgSpace.s4,
                  RgSpace.s4,
                  RgSpace.s3,
                ),
                children: [
                  Text('Kenapa tidak cocok?', style: RgType.title),
                  const SizedBox(height: 4),
                  Text(komponen.nama, style: RgType.caption),
                  const SizedBox(height: RgSpace.s4),
                  for (var i = 0; i < alasan.length; i++) ...[
                    if (i > 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: RgSpace.s4),
                        child: Divider(height: 1),
                      ),
                    _BlokAlasan(alasan: alasan[i]),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(RgSpace.s4),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: RgColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Tutup'),
                    ),
                  ),
                  if (adaSaran && onPakaiSaran != null) ...[
                    const SizedBox(width: RgSpace.s3),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onPakaiSaran!();
                        },
                        child: const Text('Pakai saran'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlokAlasan extends StatelessWidget {
  const _BlokAlasan({required this.alasan});

  final ConstraintReason alasan;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          alasan.kode.toUpperCase(),
          style: RgType.overline.copyWith(color: RgColors.danger),
        ),
        const SizedBox(height: 6),
        Text(alasan.pesan, style: RgType.body),
        if (alasan.terperinci.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(alasan.terperinci, style: RgType.caption),
        ],
        if (alasan.saran != null) ...[
          const SizedBox(height: RgSpace.s3),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: RgColors.surface,
              borderRadius: BorderRadius.circular(RgRadius.xs),
              border: Border.all(
                color: RgColors.success.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.arrow_forward, size: 14, color: RgColors.success),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ganti ke: ${alasan.saran}',
                    style: RgType.caption.copyWith(color: RgColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
