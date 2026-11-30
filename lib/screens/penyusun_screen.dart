import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/build_config.dart';
import '../models/pc_component.dart';
import '../providers/configurator_provider.dart';
import '../theme/app_radius.dart';
import '../theme/design_tokens.dart';
import '../utils/currency_formatter.dart';
import '../widgets/daftar_komponen.dart';
import '../widgets/panel_daya.dart';
import '../widgets/visual.dart';
import 'ringkasan_screen.dart';

/// Penyusun rakitan langkah demi langkah.
class PenyusunScreen extends StatelessWidget {
  const PenyusunScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ConfiguratorProvider>();
    final tipe = prov.tipeSaatIni;
    final langkah = prov.langkah;
    final total = prov.langkahAktif.length;
    final psuTerkunci = tipe == ComponentType.psu && !prov.bolehPilihPsu;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 200,
        leading: TextButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, size: RgSize.iconMd),
          label: const Text('Kembali ke dashboard'),
          style: TextButton.styleFrom(
            foregroundColor: RgColors.textPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
        ),
        title: const SizedBox.shrink(),
        actions: [
          TextButton(
            onPressed: () => _konfirmasiBersihkan(context, prov),
            child: const Text('Bersihkan'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          _KepalaLangkah(
            prov: prov,
            tipe: tipe,
            langkah: langkah,
            total: total,
          ),
          const Divider(height: 1),
          Expanded(
            child: psuTerkunci
                ? _PsuTerkunci(prov: prov)
                : Column(
                    children: [
                      if (tipe == ComponentType.psu) PanelDaya(prov: prov),
                      Expanded(
                        child: DaftarKomponen(
                          key: ValueKey(tipe),
                          tipe: tipe,
                          paddingBawah: RgSpace.s4,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
      bottomNavigationBar: _BarBawah(prov: prov, tipe: tipe),
    );
  }

  Future<void> _konfirmasiBersihkan(
    BuildContext context,
    ConfiguratorProvider prov,
  ) async {
    if (prov.config.jumlahTerpilih == 0) return;
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bersihkan rakitan?'),
        content: const Text(
          'Semua komponen yang sudah dipilih akan dilepas. Tindakan ini tidak '
          'bisa dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Bersihkan', style: TextStyle(color: RgColors.danger)),
          ),
        ],
      ),
    );
    if (ya == true) prov.bersihkan();
  }
}

/// Keadaan ketika langkah catu daya belum boleh diisi.
class _PsuTerkunci extends StatelessWidget {
  const _PsuTerkunci({required this.prov});
  final ConfiguratorProvider prov;

  @override
  Widget build(BuildContext context) {
    final c = prov.config;
    final belum = <String>[
      if (c.casing == null) 'casing',
      if (c.cpu == null) 'prosesor',
      if (c.motherboard == null) 'motherboard',
      if (c.gpu == null) 'kartu grafis',
      if (c.cooler == null) 'pendingin',
      if (c.ram.isEmpty) 'memori',
      if (c.storage.isEmpty) 'penyimpanan',
    ];
    return ListView(
      padding: const EdgeInsets.all(RgSpace.s4),
      children: [
        KeadaanKosong(
          ikon: Icons.bolt_outlined,
          judul: 'PSU belum bisa dipilih',
          pesan:
              'Lengkapi ${belum.join(', ')} lebih dulu. Kebutuhan daya baru '
              'bisa dihitung setelah komponen lain terpasang.',
        ),
        const SizedBox(height: RgSpace.s4),
        KotakPesan(
          pesan:
              'Rekomendasi memakai cadangan daya 20-35 persen dari daya '
              'terpakai, supaya catu daya tidak bekerja mendekati batas.',
        ),
        const SizedBox(height: RgSpace.s4),
        OutlinedButton(
          onPressed: () => prov.keLangkah(0),
          child: const Text('Kembali ke langkah pertama'),
        ),
        const SizedBox(height: RgSpace.s2),
        if (prov.langkahBelumTerisi >= 0)
          TextButton(
            onPressed: () => prov.keLangkah(prov.langkahBelumTerisi),
            child: Text(
              'Kembali ke halaman yang belum diisi '
              '(langkah ${prov.langkahBelumTerisi + 1})',
            ),
          ),
      ],
    );
  }
}

class _KepalaLangkah extends StatelessWidget {
  const _KepalaLangkah({
    required this.prov,
    required this.tipe,
    required this.langkah,
    required this.total,
  });

  final ConfiguratorProvider prov;
  final ComponentType tipe;
  final int langkah;
  final int total;

  @override
  Widget build(BuildContext context) {
    final syarat = _syaratTerkunci(prov);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RgSpace.s4,
        RgSpace.s3,
        RgSpace.s4,
        RgSpace.s3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Pilih ${tipe.label}', style: RgType.title)),
              _ChipMode(prov: prov),
            ],
          ),
          if (syarat.isNotEmpty) ...[
            const SizedBox(height: 4),
            SizedBox(
              height: 18,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [Text(syarat.join('  ·  '), style: RgType.caption)],
              ),
            ),
          ],
          const SizedBox(height: RgSpace.s3),
          Row(
            children: [
              for (var i = 0; i < total; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: RgDur.base,
                    curve: Curves.easeOutCubic,
                    height: 7,
                    margin: EdgeInsets.only(right: i == total - 1 ? 0 : 4),
                    decoration: BoxDecoration(
                      color: i < langkah
                          ? RgColors.accent
                          : (i == langkah
                                ? RgColors.brand
                                : RgColors.surfaceRaised),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                '${prov.config.jumlahTerpilih}/${prov.config.jumlahWajib} komponen',
                style: RgType.micro,
              ),
              const Spacer(),
              if (prov.config.budget != null)
                InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  onTap: () => _aturAnggaran(context, prov),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: RgColors.brandSoft,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.savings_rounded,
                          size: 13,
                          color: RgColors.brandDeep,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Anggaran ${Fmt.rupiahRingkas(prov.config.budget!)}',
                          style: RgType.micro.copyWith(
                            color: RgColors.brandDeep,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  List<String> _syaratTerkunci(ConfiguratorProvider prov) {
    final c = prov.config;
    return switch (tipe) {
      ComponentType.motherboard => [
        if (c.cpu?.socketType != null) 'Socket ${c.cpu!.socketType}',
        if (c.cpu?.ramType != null) c.cpu!.ramType!,
        if (c.casing != null) 'Muat ${c.casing!.formFactors.join('/')}',
      ],
      ComponentType.ram => [
        if (c.motherboard?.ramType != null) c.motherboard!.ramType!,
        if (c.motherboard?.ramSlots != null) '${c.motherboard!.ramSlots} slot',
      ],
      ComponentType.cooler => [
        if (c.cpu?.peakTdpWatt != null) 'TDP ${c.cpu!.peakTdpWatt} W',
        if (c.casing?.maxCoolerHeightMm != null)
          'Tinggi maks ${c.casing!.maxCoolerHeightMm} mm',
      ],
      ComponentType.gpu => [
        if (c.casing?.maxGpuLengthMm != null)
          'Panjang maks ${c.casing!.maxGpuLengthMm} mm',
      ],
      ComponentType.casing => [
        if (c.motherboard?.formFactor != null)
          'Papan ${c.motherboard!.formFactor}',
        if (c.gpu?.lengthMm != null) 'GPU ${c.gpu!.lengthMm} mm',
        if (c.cooler?.heightMm != null) 'Cooler ${c.cooler!.heightMm} mm',
      ],
      ComponentType.psu => [
        'Terpakai ${prov.totalDaya} W',
        'Butuh ${prov.rekomendasiPsu} W',
      ],
      _ => const [],
    };
  }
}

class _ChipMode extends StatelessWidget {
  const _ChipMode({required this.prov});
  final ConfiguratorProvider prov;

  @override
  Widget build(BuildContext context) {
    final estetika = prov.config.mode == BuildMode.casingFirst;
    return InkWell(
      borderRadius: BorderRadius.circular(RgRadius.xs),
      onTap: () =>
          prov.gantiMode(estetika ? BuildMode.cpuFirst : BuildMode.casingFirst),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: RgColors.accentTint,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              estetika ? Icons.palette_rounded : Icons.tune_rounded,
              size: 14,
              color: RgColors.accent,
            ),
            const SizedBox(width: 5),
            Text(
              estetika ? 'Estetika' : 'Kebutuhan',
              style: RgType.micro.copyWith(
                color: RgColors.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bilah bawah berisi tiga tombol: Lewati, Kembali, Lanjut.
class _BarBawah extends StatelessWidget {
  const _BarBawah({required this.prov, required this.tipe});
  final ConfiguratorProvider prov;
  final ComponentType tipe;

  @override
  Widget build(BuildContext context) {
    final bawah = MediaQuery.of(context).padding.bottom;
    final pertama = prov.langkah == 0;
    final terakhir = prov.langkah >= prov.langkahAktif.length - 1;

    return Container(
      padding: EdgeInsets.fromLTRB(
        RgSpace.s4,
        RgSpace.s3,
        RgSpace.s4,
        RgSpace.s3 + bawah,
      ),
      decoration: BoxDecoration(
        color: RgColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
        boxShadow: [
          BoxShadow(
            color: Color(0x141E3A8A),
            offset: Offset(0, -8),
            blurRadius: 24,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Total rakitan', style: RgType.overline),
                    const SizedBox(height: 2),
                    Text(Fmt.rupiah(prov.totalHarga), style: RgType.numericLg),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: RgColors.accentTint,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '${prov.langkah + 1}/${prov.langkahAktif.length}',
                  style: RgType.numeric.copyWith(
                    fontSize: 13,
                    color: RgColors.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: RgSpace.s3),
          Row(
            children: [
              SizedBox(
                width: 88,
                child: OutlinedButton(
                  onPressed: terakhir ? null : () => prov.maju(),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    foregroundColor: RgColors.textSecondary,
                  ),
                  child: const Text('Lewati', maxLines: 1, softWrap: false),
                ),
              ),
              const SizedBox(width: RgSpace.s2),
              SizedBox(
                width: 88,
                child: OutlinedButton(
                  onPressed: pertama ? null : () => prov.mundur(),
                  style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                  child: const Text('Kembali', maxLines: 1, softWrap: false),
                ),
              ),
              const SizedBox(width: RgSpace.s2),
              Expanded(
                child: FilledButton(
                  onPressed: () => _lanjut(context, terakhir),
                  child: Text(terakhir ? 'Lihat ringkasan' : 'Lanjut'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _lanjut(BuildContext context, bool terakhir) {
    if (terakhir) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const RingkasanScreen()));
    } else {
      prov.maju();
    }
  }
}

/// Mengatur batas anggaran rakitan.
Future<void> _aturAnggaran(
  BuildContext context,
  ConfiguratorProvider prov,
) async {
  final ctrl = TextEditingController(
    text: prov.config.budget?.toString() ?? '',
  );
  final hasil = await showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Batas anggaran'),
      content: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        autofocus: true,
        style: RgType.numeric,
        decoration: const InputDecoration(
          prefixText: 'Rp ',
          hintText: '10000000',
          helperText: 'Kosongkan bila tidak memakai batas.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () {
            final n = int.tryParse(ctrl.text.trim());
            Navigator.of(ctx).pop(n ?? 0);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  if (hasil != null) {
    prov.aturAnggaran(hasil);
  }
}
