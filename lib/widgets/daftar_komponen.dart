import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pc_component.dart';
import '../providers/configurator_provider.dart';
import '../theme/design_tokens.dart';
import '../utils/currency_formatter.dart';
import 'sheet_alasan.dart';
import 'visual.dart';

/// Daftar komponen dengan dua lapis saringan.
///
/// Lapis pertama menyaring merek, lapis kedua mengatur urutan. Dipakai di dua
/// mode: [modeJelajah] untuk melihat katalog (tanpa status kecocokan) dan mode
/// perakitan (dengan status, alasan, dan pemilihan).
class DaftarKomponen extends StatefulWidget {
  const DaftarKomponen({
    super.key,
    required this.tipe,
    this.modeJelajah = false,
    this.onPilih,
    this.paddingBawah = RgSpace.s6,
    this.header,
  });

  final ComponentType tipe;
  final bool modeJelajah;
  final ValueChanged<PcComponent>? onPilih;
  final double paddingBawah;
  final Widget? header;

  @override
  State<DaftarKomponen> createState() => _DaftarKomponenState();
}

class _DaftarKomponenState extends State<DaftarKomponen> {
  final _cari = TextEditingController();
  String _kueri = '';

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ConfiguratorProvider>();
    final semua = prov.kandidatTerfilter(widget.tipe);
    final hasil = _kueri.isEmpty
        ? semua
        : semua
              .where((k) => k.teksCari.contains(_kueri.toLowerCase()))
              .toList();
    final merek = prov.merekTersedia(widget.tipe);
    final faset = prov.fasetTersedia(widget.tipe);

    return Column(
      children: [
        if (widget.header != null) widget.header!,
        Padding(
          padding: const EdgeInsets.fromLTRB(
            RgSpace.s4,
            RgSpace.s3,
            RgSpace.s4,
            0,
          ),
          child: _KotakCari(
            controller: _cari,
            onUbah: (v) => setState(() => _kueri = v),
          ),
        ),

        // ------------- lapis 1: merek dan ukuran, satu baris supaya tidak tinggi
        if (merek.length > 1 || faset.length > 1) ...[
          const SizedBox(height: RgSpace.s2),
          _BarisChip(
            judul: 'Saring',
            children: [
              if (merek.length > 1) ...[
                ChipSaring(
                  label: 'Semua',
                  aktif: prov.merekAktif == null,
                  aktifTerang: true,
                  onTap: () => prov.aturMerek(null),
                ),
                for (final m in merek)
                  ChipSaring(
                    label: m,
                    aktif: prov.merekAktif == m,
                    onTap: () =>
                        prov.aturMerek(prov.merekAktif == m ? null : m),
                  ),
              ],
              if (merek.length > 1 && faset.length > 1) const _PemisahChip(),
              if (faset.length > 1) ...[
                ChipSaring(
                  label:
                      'Semua ${ConfiguratorProvider.labelFaset(widget.tipe).toLowerCase()}',
                  aktif: prov.fasetAktif == null,
                  aktifTerang: true,
                  onTap: () => prov.aturFaset(null),
                ),
                for (final f in faset)
                  ChipSaring(
                    label: f,
                    aktif: prov.fasetAktif == f,
                    onTap: () =>
                        prov.aturFaset(prov.fasetAktif == f ? null : f),
                  ),
              ],
            ],
          ),
        ],

        // ------------------------------------------------ lapis 2: urutan
        const SizedBox(height: RgSpace.s1),
        _BarisChip(
          judul: 'Urutkan',
          children: [
            for (final u in UrutanKomponen.values)
              if (!widget.modeJelajah ||
                  (u != UrutanKomponen.cocok &&
                      u != UrutanKomponen.pertimbangan))
                ChipSaring(
                  label: u.label,
                  aktif: prov.urutan == u,
                  aktifTerang: true,
                  onTap: () => prov.aturUrutan(u),
                ),
          ],
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(
            RgSpace.s4,
            RgSpace.s2,
            RgSpace.s4,
            0,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${hasil.length} komponen'
              '${prov.merekAktif != null ? ' · ${prov.merekAktif}' : ''}'
              '${prov.fasetAktif != null ? ' · ${prov.fasetAktif}' : ''}',
              style: RgType.caption,
            ),
          ),
        ),
        const SizedBox(height: RgSpace.s2),
        const Divider(height: 1),

        Expanded(
          child: hasil.isEmpty
              ? KeadaanKosong(
                  ikon: Icons.search_off,
                  judul: 'Tidak ada hasil',
                  pesan: _kueri.isEmpty
                      ? 'Belum ada komponen pada saringan ini.'
                      : 'Tidak ada yang cocok dengan «$_kueri».',
                  aksi: TextButton(
                    onPressed: () {
                      _cari.clear();
                      prov.aturMerek(null);
                      prov.aturUrutan(UrutanKomponen.semua);
                      setState(() => _kueri = '');
                    },
                    child: const Text('Hapus filter'),
                  ),
                )
              : ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    RgSpace.s4,
                    RgSpace.s3,
                    RgSpace.s4,
                    widget.paddingBawah,
                  ),
                  itemCount: hasil.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: RgSpace.s3),
                  itemBuilder: (ctx, i) {
                    final k = hasil[i];
                    if (widget.modeJelajah) {
                      return _KartuJelajah(
                        komponen: k,
                        onTap: () => _bukaRincian(ctx, k),
                      );
                    }
                    final status = prov.status(k);
                    return KartuKomponen(
                      komponen: k,
                      status: status,
                      terpilih: prov.config.slot(widget.tipe)?.id == k.id,
                      onTap: () => (widget.onPilih ?? prov.pilih)(k),
                      onLihatAlasan: () => tampilkanAlasan(
                        ctx,
                        komponen: k,
                        alasan: status.alasan,
                      ),
                      onDetail: () => _bukaRincian(ctx, k),
                      onKetukStatus: status.alasan.isEmpty
                          ? null
                          : () => tampilkanAlasan(
                              ctx,
                              komponen: k,
                              alasan: status.alasan,
                            ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _bukaRincian(BuildContext context, PcComponent k) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      barrierColor: RgColors.scrim,
      builder: (ctx) => _SheetRincian(komponen: k),
    );
  }
}

/// Garis pemisah tipis di dalam baris chip yang bisa digeser.
class _PemisahChip extends StatelessWidget {
  const _PemisahChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: RgSpace.s2),
      color: RgColors.border,
    );
  }
}

class _BarisChip extends StatelessWidget {
  const _BarisChip({required this.judul, required this.children});

  final String judul;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: RgSpace.s4,
          vertical: 4,
        ),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: RgSpace.s2),
        itemBuilder: (_, i) => children[i],
      ),
    );
  }
}

/// Kartu komponen versi jelajah: tanpa status kecocokan, hanya spesifikasi dan
/// harga. Dipakai dari ikon pencarian di beranda.
class _KartuJelajah extends StatelessWidget {
  const _KartuJelajah({required this.komponen, required this.onTap});

  final PcComponent komponen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${komponen.nama}, ${Fmt.rupiah(komponen.harga)}',
      child: Material(
        color: RgColors.surface,
        borderRadius: BorderRadius.circular(RgRadius.sm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(RgRadius.sm),
          splashColor: RgColors.ripple,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: RgSize.componentCardMin,
            ),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(RgRadius.sm),
              border: Border.all(color: RgColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GambarKomponen(komponen: komponen),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        komponen.nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: RgType.subtitle.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        komponen.specRingkas.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RgType.caption,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              Fmt.rupiah(komponen.harga),
                              style: RgType.numeric,
                            ),
                          ),
                          LencanaStok(status: komponen.ketersediaan),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const LabelDetail(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetRincian extends StatelessWidget {
  const _SheetRincian({required this.komponen});
  final PcComponent komponen;

  @override
  Widget build(BuildContext context) {
    final tinggi = MediaQuery.of(context).size.height;
    final rincian = <(String, String)>[
      ('Jenis', komponen.type.label),
      if (komponen.spesifikasiLengkap.isEmpty)
        for (final s in komponen.specRingkas) ('Spesifikasi', s)
      else
        for (final e in komponen.spesifikasiLengkap.entries) (e.key, e.value),
      if (komponen.tierGaming != null)
        (
          'Kelas performa',
          '${komponen.tierGaming} dari 10'
              '${komponen.tierPersen == null ? '' : ' (${komponen.tierPersen!.toStringAsFixed(0)}% dari tercepat)'}',
        ),
      if (komponen.skorSingle != null)
        ('Cinebench R23 single', '${komponen.skorSingle}'),
      if (komponen.skorMulti != null)
        ('Cinebench R23 multi', '${komponen.skorMulti}'),
      if (komponen.skorTimeSpy != null)
        ('3DMark Time Spy', '${komponen.skorTimeSpy}'),
      ('Harga', Fmt.rupiah(komponen.harga)),
      ('Ketersediaan', komponen.ketersediaan),
      (
        'Sumber harga',
        komponen.hargaSumber == 'toko' ? 'Harga toko' : 'Estimasi katalog',
      ),
    ];

    return Container(
      constraints: BoxConstraints(maxHeight: tinggi * 0.8),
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
                padding: const EdgeInsets.all(RgSpace.s4),
                children: [
                  Row(
                    children: [
                      GambarKomponen(komponen: komponen, ukuran: 72),
                      const SizedBox(width: RgSpace.s3),
                      Expanded(
                        child: Text(komponen.nama, style: RgType.subtitle),
                      ),
                    ],
                  ),
                  const SizedBox(height: RgSpace.s4),
                  const Divider(height: 1),
                  for (final (label, nilai) in rincian)
                    BarisSpesifikasi(label: label, nilai: nilai),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(RgSpace.s4),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: RgColors.border)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Tutup'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KotakCari extends StatefulWidget {
  const _KotakCari({required this.controller, required this.onUbah});
  final TextEditingController controller;
  final ValueChanged<String> onUbah;

  @override
  State<_KotakCari> createState() => _KotakCariState();
}

class _KotakCariState extends State<_KotakCari> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      onChanged: widget.onUbah,
      textInputAction: TextInputAction.search,
      autocorrect: false,
      enableSuggestions: false,
      style: RgType.body,
      decoration: InputDecoration(
        isDense: true,
        hintText: 'Cari komponen, mis. RTX 4060',
        prefixIcon: Icon(
          Icons.search,
          size: RgSize.iconMd,
          color: RgColors.textSecondary,
        ),
        suffixIcon: widget.controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.close, size: RgSize.iconMd),
                onPressed: () {
                  widget.controller.clear();
                  widget.onUbah('');
                  setState(() {});
                },
              ),
      ),
    );
  }
}
