import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/component_repository.dart';
import '../models/build_config.dart';
import '../models/constraint_result.dart';
import '../models/pc_component.dart';
import '../providers/auth_provider.dart';
import '../providers/configurator_provider.dart';
import '../theme/design_tokens.dart';
import '../utils/currency_formatter.dart';
import '../widgets/visual.dart';
import 'bundle_screen.dart';
import 'jelajah_screen.dart';
import 'penyusun_screen.dart';
import 'rakitan_screen.dart';

/// Beranda pengguna: rakitan berjalan, jalan masuk cepat, kategori, riwayat.
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final prov = context.watch<ConfiguratorProvider>();
    final repo = context.watch<ComponentRepository>();
    final config = prov.config;
    final adaIsi = config.jumlahTerpilih > 0;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('RIGCRAFT', style: RgType.overline),
            const SizedBox(height: 2),
            Text(
              'Halo, ${auth.nama.isEmpty ? 'Guest' : auth.nama}.',
              style: RgType.title.copyWith(fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Jelajah komponen',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const JelajahScreen()),
            ),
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
          if (adaIsi)
            _KartuRakitanAktif(prov: prov)
          else
            Container(
              padding: const EdgeInsets.all(RgSpace.s5),
              decoration: BoxDecoration(
                color: RgColors.surface,
                borderRadius: BorderRadius.circular(RgRadius.sm),
                border: Border.all(color: RgColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('BELUM ADA RAKITAN', style: RgType.overline),
                  const SizedBox(height: RgSpace.s2),
                  Text(
                    'Mulai dari anggaran dan kebutuhan, atau pilih casing lebih '
                    'dulu bila sudah ada bentuk yang diincar.',
                    style: RgType.caption,
                  ),
                  const SizedBox(height: RgSpace.s4),
                  FilledButton(
                    onPressed: () => bukaRakit(context, const PenyusunScreen()),
                    child: const Text('Mulai rakit'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: RgSpace.s5),
          OutlinedButton.icon(
            onPressed: () {
              if (context.read<AuthProvider>().tamu) {
                context.read<AuthProvider>().tolakTamu('memulai rakitan');
                return;
              }
              prov.gantiMode(BuildMode.cpuFirst);
              prov.bersihkan();
              bukaRakit(context, const PenyusunScreen());
            },
            icon: const Icon(Icons.tune, size: RgSize.iconMd),
            label: const Text('Rakit dari nol'),
          ),
          const SizedBox(height: RgSpace.s2),
          OutlinedButton.icon(
            onPressed: () => bukaRakit(context, const BundleScreen()),
            icon: const Icon(Icons.inventory_2_outlined, size: RgSize.iconMd),
            label: const Text('Pilih dari bundle'),
          ),
          const SizedBox(height: RgSpace.s5),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: RgSpace.s3,
            crossAxisSpacing: RgSpace.s3,
            childAspectRatio: 2.6,
            children: [
              for (final t in ComponentType.values)
                _KartuKategori(tipe: t, jumlah: repo.jumlahPerTipe[t] ?? 0),
            ],
          ),
          const SizedBox(height: RgSpace.s6),

          // ------------------------------------------ rakitan tersimpan
          Center(
            child: Text(
              'Rakitan Yang Tersimpan',
              style: RgType.subtitle.copyWith(color: RgColors.textPrimary),
            ),
          ),
          const SizedBox(height: RgSpace.s2),
          Center(
            child: Text(
              repo.riwayat.isEmpty
                  ? 'Belum ada rakitan yang kamu simpan.'
                  : '${repo.riwayat.length} rakitan tersimpan.',
              style: RgType.caption,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: RgSpace.s3),
          Center(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RakitanScreen()),
              ),
              child: const Text('Lihat selengkapnya'),
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuRakitanAktif extends StatelessWidget {
  const _KartuRakitanAktif({required this.prov});
  final ConfiguratorProvider prov;

  @override
  Widget build(BuildContext context) {
    final c = prov.config;
    final status = prov.statusKeseluruhan;
    return Container(
      padding: const EdgeInsets.all(RgSpace.s4),
      decoration: BoxDecoration(
        color: RgColors.surface,
        borderRadius: BorderRadius.circular(RgRadius.sm),
        border: Border.all(color: RgColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('RAKITAN AKTIF', style: RgType.overline),
          const SizedBox(height: RgSpace.s2),
          Text(c.mode.label, style: RgType.subtitle),
          const SizedBox(height: RgSpace.s3),
          _BlokProgres(jumlah: c.jumlahTerpilih, total: c.jumlahWajib),
          const SizedBox(height: RgSpace.s3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${c.jumlahTerpilih}/${c.jumlahWajib} komponen',
                      style: RgType.caption,
                    ),
                    const SizedBox(height: 2),
                    Text(Fmt.rupiah(prov.totalHarga), style: RgType.numericLg),
                  ],
                ),
              ),
              if (c.budget != null)
                Text(
                  'dari ${Fmt.rupiahRingkas(c.budget!)}',
                  style: RgType.caption,
                ),
            ],
          ),
          const SizedBox(height: RgSpace.s3),
          StripStatus(
            status: status,
            judul: status == CompatStatus.kompatibel
                ? 'Rakitan lolos pemeriksaan'
                : 'Perlu ditinjau',
            keterangan: prov.catatanRingkas,
          ),
          const SizedBox(height: RgSpace.s3),
          FilledButton(
            onPressed: () => bukaRakit(context, const PenyusunScreen()),
            child: const Text('Lanjut merakit'),
          ),
        ],
      ),
    );
  }
}

class _BlokProgres extends StatelessWidget {
  const _BlokProgres({required this.jumlah, required this.total});
  final int jumlah;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: i == total - 1 ? 0 : 3),
              decoration: BoxDecoration(
                color: i < jumlah ? RgColors.accent : RgColors.surfaceRaised,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    );
  }
}

class _KartuKategori extends StatelessWidget {
  const _KartuKategori({required this.tipe, required this.jumlah});
  final ComponentType tipe;
  final int jumlah;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RgColors.surface,
      borderRadius: BorderRadius.circular(RgRadius.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(RgRadius.sm),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => JelajahScreen(tipeAwal: tipe)),
        ),
        child: Container(
          padding: const EdgeInsets.all(RgSpace.s3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(RgRadius.sm),
            border: Border.all(color: RgColors.border),
          ),
          child: Row(
            children: [
              Icon(ikonTipe(tipe), size: RgSize.iconMd,
                  color: RgColors.textSecondary),
              const SizedBox(width: RgSpace.s2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tipe.label,
                      style: RgType.label.copyWith(fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text('$jumlah item', style: RgType.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Guest yang mencoba memulai rakitan langsung dipulangkan ke layar masuk.
/// Tombol guest sudah dihapus dari layar masuk, jadi tidak ada jalan memutar.
void bukaRakit(BuildContext context, Widget layar) {
  final auth = context.read<AuthProvider>();
  if (auth.tamu) {
    auth.tolakTamu('memulai rakitan');
    return;
  }
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => layar));
}
