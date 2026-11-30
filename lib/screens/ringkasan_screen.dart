import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/component_repository.dart';
import '../models/build_config.dart';
import '../models/constraint_result.dart';
import '../models/pc_component.dart';
import '../providers/configurator_provider.dart';
import '../theme/design_tokens.dart';
import '../utils/currency_formatter.dart';
import '../widgets/visual.dart';
import 'katalog_screen.dart';

/// Ringkasan rakitan: status, delapan slot, daya, catatan, total.
class RingkasanScreen extends StatelessWidget {
  const RingkasanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ConfiguratorProvider>();
    final c = prov.config;
    final status = prov.statusKeseluruhan;
    // Jumlah komponen yang punya catatan, dipakai pada judul bagian Catatan.
    final perhatian = c.semuaKomponen
        .where((k) => prov.status(k).alasan.isNotEmpty)
        .length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Ringkasan'),
        actions: [
          IconButton(
            tooltip: 'Simpan rakitan',
            icon: const Icon(Icons.save_outlined),
            onPressed: () => _simpan(context, prov),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          RgSpace.s4,
          RgSpace.s4,
          RgSpace.s4,
          RgSpace.s6,
        ),
        children: [
          StripStatus(
            status: status,
            judul: switch (status) {
              CompatStatus.kompatibel => 'Semua komponen cocok',
              CompatStatus.peringatan => 'Ada yang perlu diperhatikan',
              CompatStatus.tidakKompatibel => 'Ada komponen tidak cocok',
              CompatStatus.terpilih => 'Rakitan siap',
            },
            keterangan: prov.catatanRingkas,
          ),
          const SizedBox(height: RgSpace.s4),
          for (final t in BuildConfig.stepCasingFirst) ...[
            _BarisSlot(tipe: t, config: c, prov: prov),
            const Divider(height: 1),
          ],
          const SizedBox(height: RgSpace.s4),
          Container(
            padding: const EdgeInsets.all(RgSpace.s3),
            decoration: BoxDecoration(
              color: RgColors.surface,
              borderRadius: BorderRadius.circular(RgRadius.sm),
              border: Border.all(color: RgColors.border),
            ),
            child: MeterDaya(
              dipakai: prov.totalDaya,
              kapasitas: c.psu?.wattage ?? prov.rekomendasiPsu,
            ),
          ),
          if (prov.totalDaya > 0) ...[
            const SizedBox(height: RgSpace.s2),
            Text(
              'Catu daya disarankan minimal ${prov.rekomendasiPsu} W.',
              style: RgType.caption,
            ),
          ],
          const SizedBox(height: RgSpace.s4),
          JudulBagian(
            perhatian == 0 ? 'Catatan' : 'Catatan · $perhatian perhatian',
          ),
          ..._catatan(prov),
          const SizedBox(height: RgSpace.s5),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TOTAL', style: RgType.overline),
                    const SizedBox(height: 2),
                    Text(Fmt.rupiah(prov.totalHarga), style: RgType.numericLg),
                    const SizedBox(height: 2),
                    Text(
                      'Estimasi harga katalog, belum termasuk ongkir.',
                      style: RgType.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: RgSpace.s4),
          FilledButton(
            onPressed: () => _simpan(context, prov),
            child: const Text('Simpan rakitan'),
          ),
          const SizedBox(height: RgSpace.s2),
          OutlinedButton(
            onPressed: () => _bagikan(context, prov),
            child: const Text('Bagikan ringkasan'),
          ),
        ],
      ),
    );
  }

  List<Widget> _catatan(ConfiguratorProvider prov) {
    final hasil = <Widget>[];
    for (final k in prov.config.semuaKomponen) {
      final s = prov.status(k);
      if (s.status == CompatStatus.tidakKompatibel ||
          s.status == CompatStatus.peringatan) {
        final alasan = s.alasan.isEmpty ? null : s.alasan.first;
        hasil.add(
          Padding(
            padding: const EdgeInsets.only(bottom: RgSpace.s2),
            child: KotakPesan(
              pesan: '${k.nama}: ${alasan?.pesan ?? 'perlu ditinjau'}',
              jenis: s.status == CompatStatus.tidakKompatibel
                  ? JenisPesan.bahaya
                  : JenisPesan.peringatan,
            ),
          ),
        );
      }
    }
    if (prov.melebihiAnggaran) {
      hasil.insert(
        0,
        Padding(
          padding: const EdgeInsets.only(bottom: RgSpace.s2),
          child: KotakPesan(
            pesan:
                'Total melebihi batas anggaran '
                '${Fmt.rupiah(prov.config.budget!)}.',
            jenis: JenisPesan.peringatan,
          ),
        ),
      );
    }
    if (hasil.isEmpty) {
      hasil.add(
        Text(
          'Tidak ada catatan. Seluruh komponen lolos pemeriksaan.',
          style: RgType.caption,
        ),
      );
    }
    return hasil;
  }

  Future<void> _simpan(BuildContext context, ConfiguratorProvider prov) async {
    if (prov.config.jumlahTerpilih == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada komponen untuk disimpan.')),
      );
      return;
    }
    final ctrl = TextEditingController(
      text: 'Rakitan ${prov.config.mode.label}',
    );
    final nama = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Simpan rakitan'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama rakitan'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (nama == null || nama.isEmpty) return;
    prov.simpan(nama);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Rakitan «$nama» tersimpan.')));
    }
  }

  Future<void> _bagikan(BuildContext context, ConfiguratorProvider prov) async {
    final repo = context.read<ComponentRepository>();
    final baris = <String>['Rakitan RigCraft'];
    for (final t in BuildConfig.stepCasingFirst) {
      final k = prov.config.slot(t);
      if (k == null) continue;
      baris.add('- ${t.label}: ${k.nama} (${Fmt.rupiah(k.harga)})');
    }
    baris.add('Total: ${Fmt.rupiah(prov.totalHarga)}');
    baris.add(
      'Daya: ${prov.totalDaya} W, PSU disarankan ${prov.rekomendasiPsu} W',
    );
    baris.add('Katalog: ${repo.semua.length} komponen');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ringkasan rakitan'),
        content: SingleChildScrollView(
          child: SelectableText(baris.join('\n'), style: RgType.caption),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

class _BarisSlot extends StatelessWidget {
  const _BarisSlot({
    required this.tipe,
    required this.config,
    required this.prov,
  });

  final ComponentType tipe;
  final BuildConfig config;
  final ConfiguratorProvider prov;

  @override
  Widget build(BuildContext context) {
    final k = config.slot(tipe);
    if (k == null) {
      return SizedBox(
        height: 64,
        child: Row(
          children: [
            Icon(
              ikonTipe(tipe),
              size: RgSize.iconMd,
              color: RgColors.textDisabled,
            ),
            const SizedBox(width: RgSpace.s3),
            Expanded(child: Text('BELUM DIPILIH', style: RgType.overline)),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => KatalogScreen(tipe: tipe)),
              ),
              child: const Text('Pilih'),
            ),
          ],
        ),
      );
    }
    final mentah = prov.status(k);
    // Di ringkasan, "Dipilih" tidak berarti apa-apa lagi karena semua slot di
    // sini memang sudah terisi. Yang berguna hanya cocok atau ada catatan.
    final status = mentah.status == CompatStatus.terpilih
        ? ConstraintResult(
            mentah.alasan.isEmpty
                ? CompatStatus.kompatibel
                : CompatStatus.peringatan,
            alasan: mentah.alasan,
          )
        : mentah;
    return SizedBox(
      height: 64,
      child: Row(
        children: [
          Icon(
            ikonTipe(tipe),
            size: RgSize.iconMd,
            color: RgColors.textSecondary,
          ),
          const SizedBox(width: RgSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  k.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RgType.body.copyWith(fontSize: 14),
                ),
                Text(tipe.label, style: RgType.caption),
              ],
            ),
          ),
          const SizedBox(width: RgSpace.s2),
          if (status.status != CompatStatus.kompatibel)
            Padding(
              padding: const EdgeInsets.only(right: RgSpace.s2),
              child: StatusInline(status: status.status),
            ),
          Text(Fmt.rupiah(k.harga), style: RgType.numeric),
        ],
      ),
    );
  }
}
