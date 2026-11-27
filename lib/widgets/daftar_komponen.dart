import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/constraint_result.dart';
import '../models/pc_component.dart';
import '../providers/configurator_provider.dart';
import '../theme/design_tokens.dart';
import 'sheet_alasan.dart';
import 'visual.dart';

/// Daftar komponen satu jenis beserta kotak cari dan penyaring.
///
/// Dipakai layar katalog maupun langkah penyusun rakitan, supaya aturan
/// pengurutan dan cara membuka alasan penolakan hanya ditulis sekali.
class DaftarKomponen extends StatefulWidget {
  const DaftarKomponen({
    super.key,
    required this.tipe,
    this.onPilih,
    this.paddingBawah = RgSpace.s6,
    this.header,
  });

  final ComponentType tipe;

  /// Bila null, memilih komponen langsung diteruskan ke ConfiguratorProvider.
  final ValueChanged<PcComponent>? onPilih;
  final double paddingBawah;
  final Widget? header;

  @override
  State<DaftarKomponen> createState() => _DaftarKomponenState();
}

class _DaftarKomponenState extends State<DaftarKomponen> {
  final _cari = TextEditingController();
  String _kueri = '';
  bool _hanyaCocok = false;

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ConfiguratorProvider>();
    final semua = provider.kandidat(widget.tipe);

    final hasil = semua.where((k) {
      if (_kueri.isNotEmpty && !k.teksCari.contains(_kueri.toLowerCase())) {
        return false;
      }
      if (_hanyaCocok && !provider.status(k).bolehDipilih) return false;
      return true;
    }).toList()
      ..sort((a, b) {
        final sa = provider.status(a).bolehDipilih ? 0 : 1;
        final sb = provider.status(b).bolehDipilih ? 0 : 1;
        if (sa != sb) return sa.compareTo(sb);
        return a.harga.compareTo(b.harga);
      });

    return Column(
      children: [
        if (widget.header != null) widget.header!,
        Padding(
          padding: const EdgeInsets.fromLTRB(RgSpace.s4, RgSpace.s3, RgSpace.s4, 0),
          child: _KotakCari(
            controller: _cari,
            onUbah: (v) => setState(() => _kueri = v),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: RgSpace.s4,
              vertical: RgSpace.s2,
            ),
            children: [
              _Chip(
                label: 'Semua',
                aktif: !_hanyaCocok,
                onTap: () => setState(() => _hanyaCocok = false),
              ),
              const SizedBox(width: RgSpace.s2),
              _Chip(
                label: 'Hanya cocok',
                aktif: _hanyaCocok,
                onTap: () => setState(() => _hanyaCocok = true),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(RgSpace.s4, 0, RgSpace.s4, RgSpace.s2),
          child: Row(
            children: [
              Text(
                '${hasil.length} komponen · urut harga terendah',
                style: RgType.caption,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: hasil.isEmpty
              ? KeadaanKosong(
                  ikon: Icons.search_off,
                  judul: 'Tidak ada hasil',
                  pesan: _kueri.isEmpty
                      ? 'Belum ada komponen pada kategori ini.'
                      : 'Tidak ada komponen yang cocok dengan «$_kueri». '
                          'Coba kata yang lebih pendek.',
                  aksi: _kueri.isEmpty
                      ? null
                      : TextButton(
                          onPressed: () {
                            _cari.clear();
                            setState(() {
                              _kueri = '';
                              _hanyaCocok = false;
                            });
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
                  separatorBuilder: (_, _) => const SizedBox(height: RgSpace.s3),
                  itemBuilder: (ctx, i) {
                    final k = hasil[i];
                    final status = provider.status(k);
                    return KartuKomponen(
                      komponen: k,
                      status: status,
                      terpilih: provider.config.slot(widget.tipe)?.id == k.id,
                      onTap: () => (widget.onPilih ?? provider.pilih)(k),
                      onLihatAlasan: () => tampilkanAlasan(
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
        prefixIcon: const Icon(Icons.search,
            size: RgSize.iconMd, color: RgColors.textSecondary),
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

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.aktif, required this.onTap});
  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: aktif,
      button: true,
      child: Material(
        color: aktif ? RgColors.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(RgRadius.xs),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(RgRadius.xs),
          child: Container(
            height: RgSize.chipHeight,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(RgRadius.xs),
            border: Border.all(
                color: aktif ? RgColors.accent : RgColors.borderStrong,
              ),
            ),
            child: Text(
              label,
              style: RgType.label.copyWith(
                color: aktif ? RgColors.onAccent : RgColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chip yang dapat dipakai ulang di layar lain.
class ChipSaring extends StatelessWidget {
  const ChipSaring({
    super.key,
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      _Chip(label: label, aktif: aktif, onTap: onTap);
}

/// Ringkasan status satu komponen untuk dipakai di layar ringkasan.
class RingkasStatus extends StatelessWidget {
  const RingkasStatus({super.key, required this.status, required this.jumlah});
  final CompatStatus status;
  final String jumlah;

  @override
  Widget build(BuildContext context) => StripStatus(
        status: status,
        judul: switch (status) {
          CompatStatus.kompatibel => 'Semua komponen cocok',
          CompatStatus.peringatan => 'Ada yang perlu diperhatikan',
          CompatStatus.tidakKompatibel => 'Ada komponen tidak cocok',
          CompatStatus.terpilih => 'Rakitan siap',
        },
        keterangan: jumlah,
      );
}
