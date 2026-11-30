import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/component_repository.dart';
import '../../models/pc_component.dart';
import '../../theme/design_tokens.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/visual.dart';
import 'admin_form_komponen_screen.dart';
import 'admin_komponen_screen.dart';
import 'admin_bundle_builder_screen.dart';

/// Dasbor admin: jumlah katalog dan jalan pintas pengelolaan.
class AdminRingkasanScreen extends StatelessWidget {
  const AdminRingkasanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ComponentRepository>();
    final perTipe = repo.jumlahPerTipe;
    final tanpaFoto = repo.semua.where((c) => c.imageAsset == null).length;
    final kategoriAktif = perTipe.values.where((n) => n > 0).length;
    final terbaru = repo.semua.reversed.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ADMIN', style: RgType.overline),
            const SizedBox(height: 2),
            Text('Ringkasan', style: RgType.title.copyWith(fontSize: 20)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang katalog',
            icon: const Icon(Icons.refresh),
            onPressed: () => repo.muat(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(RgSpace.s4),
        children: [
          Row(
            children: [
              Expanded(
                child: KartuStatistik(
                  label: 'Komponen',
                  nilai: '${repo.semua.length}',
                  keterangan: '$kategoriAktif kategori terisi',
                ),
              ),
              const SizedBox(width: RgSpace.s3),
              Expanded(
                child: KartuStatistik(
                  label: 'Bundle',
                  nilai: '${repo.bundles.length}',
                  keterangan: repo.bundles.isEmpty
                      ? 'Belum ada bundle'
                      : '${repo.bundles.map((b) => b.kategori).toSet().length} kategori',
                ),
              ),
            ],
          ),
          const SizedBox(height: RgSpace.s3),
          Row(
            children: [
              Expanded(
                child: KartuStatistik(
                  label: 'Rakitan user',
                  nilai: '${repo.riwayat.length}',
                  keterangan: 'Tersimpan di perangkat ini',
                ),
              ),
              const SizedBox(width: RgSpace.s3),
              Expanded(
                child: KartuStatistik(
                  label: 'Tanpa foto',
                  nilai: '$tanpaFoto',
                  keterangan: tanpaFoto == 0
                      ? 'Semua punya gambar'
                      : 'Tampil ikon kategori',
                  sorot: tanpaFoto == 0 ? null : RgColors.warning,
                ),
              ),
            ],
          ),
          if (tanpaFoto > 0) ...[
            const SizedBox(height: RgSpace.s3),
            KotakPesan(
              pesan:
                  '$tanpaFoto komponen belum punya berkas gambar. Kartunya '
                  'tetap tampil dengan ikon kategori.',
              jenis: JenisPesan.peringatan,
            ),
          ],
          const SizedBox(height: RgSpace.s5),
          const JudulBagian('Aksi cepat'),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AdminFormKomponenScreen(),
              ),
            ),
            icon: const Icon(Icons.add, size: RgSize.iconMd),
            label: const Text('Tambah komponen'),
          ),
          const SizedBox(height: RgSpace.s2),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AdminBundleBuilderScreen(),
              ),
            ),
            icon: const Icon(Icons.layers_outlined, size: RgSize.iconMd),
            label: const Text('Tambah bundle'),
          ),
          const SizedBox(height: RgSpace.s5),
          const JudulBagian('Terbaru'),
          if (terbaru.isEmpty)
            Text('Belum ada komponen.', style: RgType.caption)
          else
            for (final c in terbaru) _BarisTerbaru(komponen: c),
          const SizedBox(height: RgSpace.s5),
          const JudulBagian('Sebaran kategori'),
          LayoutBuilder(
            builder: (ctx, batas) {
              // Dua kolom: kartu persegi panjang, bukan baris titik-titik.
              final lebar = (batas.maxWidth - RgSpace.s3) / 2;
              return Wrap(
                spacing: RgSpace.s3,
                runSpacing: RgSpace.s3,
                children: [
                  for (final t in ComponentType.values)
                    SizedBox(
                      width: lebar,
                      child: _KartuKategori(tipe: t, jumlah: perTipe[t] ?? 0),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BarisTerbaru extends StatelessWidget {
  const _BarisTerbaru({required this.komponen});
  final PcComponent komponen;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: RgColors.border)),
      ),
      child: Row(
        children: [
          GambarKomponen(
            komponen: komponen,
            ukuran: 32,
            radius: RgRadius.xs,
            padding: 2,
          ),
          const SizedBox(width: RgSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  komponen.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RgType.label.copyWith(fontSize: 13),
                ),
                Text(komponen.type.label, style: RgType.caption),
              ],
            ),
          ),
          Text(
            Fmt.rupiahRingkas(komponen.harga),
            style: RgType.numeric.copyWith(
              fontSize: 13,
              color: RgColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu sebaran satu jenis komponen. Bisa diketuk untuk membuka daftar
/// komponen yang sudah disaring ke jenis itu.
class _KartuKategori extends StatelessWidget {
  const _KartuKategori({required this.tipe, required this.jumlah});

  final ComponentType tipe;
  final int jumlah;

  @override
  Widget build(BuildContext context) {
    final kosong = jumlah == 0;
    return Material(
      color: RgColors.surface,
      borderRadius: BorderRadius.circular(RgRadius.sm),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AdminKomponenScreen(tipeAwal: tipe),
          ),
        ),
        borderRadius: BorderRadius.circular(RgRadius.sm),
        splashColor: RgColors.ripple,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.all(RgSpace.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(RgRadius.sm),
            border: Border.all(
              color: kosong ? RgColors.warning : RgColors.border,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  tipe.label,
                  style: RgType.label.copyWith(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: RgSpace.s2),
              Text(
                '$jumlah',
                style: RgType.numeric.copyWith(
                  color: kosong ? RgColors.warning : RgColors.textPrimary,
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 16,
                color: RgColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
