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
import 'katalog_screen.dart';
import 'penyusun_screen.dart';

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
              'Halo, ${auth.nama.isEmpty ? 'Tamu' : auth.nama}.',
              style: RgType.title.copyWith(fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Cari komponen',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const KatalogScreen(tipe: ComponentType.cpu),
              ),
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
          // ---------------------------------------------------- rakitan aktif
          if (adaIsi) ...[
            _KartuRakitanAktif(prov: prov),
          ] else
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
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PenyusunScreen()),
                    ),
                    child: const Text('Mulai rakit'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: RgSpace.s5),

          // ---------------------------------------------------------- mulai
          const JudulBagian('Mulai', nomor: '01'),
          OutlinedButton.icon(
            onPressed: () {
              prov.gantiMode(BuildMode.cpuFirst);
              prov.bersihkan();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PenyusunScreen()),
              );
            },
            icon: const Icon(Icons.tune, size: RgSize.iconMd),
            label: const Text('Rakit dari nol'),
          ),
          const SizedBox(height: RgSpace.s2),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BundleScreen()),
            ),
            icon: const Icon(Icons.inventory_2_outlined, size: RgSize.iconMd),
            label: const Text('Pilih dari bundle'),
          ),
          const SizedBox(height: RgSpace.s5),

          // ------------------------------------------------------- kategori
          const JudulBagian('Kategori', nomor: '02'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: RgSpace.s3,
            crossAxisSpacing: RgSpace.s3,
            childAspectRatio: 2.6,
            children: [
              for (final t in ComponentType.values)
                _KartuKategori(
                  tipe: t,
                  jumlah: repo.jumlahPerTipe[t] ?? 0,
                ),
            ],
          ),
          const SizedBox(height: RgSpace.s5),

          // -------------------------------------------------------- riwayat
          JudulBagian(
            'Rakitan tersimpan',
            nomor: '03',
            aksi: repo.riwayat.isEmpty
                ? null
                : TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const _DaftarRakitanScreen(),
                      ),
                    ),
                    child: const Text('Lihat semua'),
                  ),
          ),
          if (repo.riwayat.isEmpty)
            Text(
              'Belum ada rakitan tersimpan. Simpan rakitan pertama dari layar '
              'ringkasan.',
              style: RgType.caption,
            )
          else
            for (final b in repo.riwayat.take(2))
              Container(
                margin: const EdgeInsets.only(bottom: RgSpace.s2),
                padding: const EdgeInsets.all(RgSpace.s3),
                decoration: BoxDecoration(
                  color: RgColors.surface,
                  borderRadius: BorderRadius.circular(RgRadius.sm),
                  border: Border.all(color: RgColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.nama, style: RgType.label),
                          const SizedBox(height: 2),
                          Text(
                            '${b.config.jumlahTerpilih} komponen',
                            style: RgType.caption,
                          ),
                        ],
                      ),
                    ),
                    Text(Fmt.rupiah(b.totalHarga), style: RgType.numeric),
                  ],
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
          _BlokProgres(
            jumlah: c.jumlahTerpilih,
            total: c.jumlahWajib,
          ),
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
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PenyusunScreen()),
            ),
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
          MaterialPageRoute(builder: (_) => KatalogScreen(tipe: tipe)),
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

/// Daftar seluruh rakitan tersimpan.
class _DaftarRakitanScreen extends StatelessWidget {
  const _DaftarRakitanScreen();

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ComponentRepository>();
    final prov = context.read<ConfiguratorProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Rakitan Saya')),
      body: repo.riwayat.isEmpty
          ? const KeadaanKosong(
              ikon: Icons.inventory_2_outlined,
              judul: 'Belum ada rakitan',
              pesan: 'Rakitan yang kamu simpan akan muncul di sini.',
            )
          : ListView.separated(
              itemCount: repo.riwayat.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (ctx, i) {
                final b = repo.riwayat[i];
                return ListTile(
                  title: Text(b.nama, style: RgType.label),
                  subtitle: Text(
                    '${b.config.jumlahTerpilih} komponen · '
                    '${b.totalDayaWatt} W · PSU ${b.rekomendasiPsuWatt} W',
                    style: RgType.caption,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(Fmt.rupiah(b.totalHarga), style: RgType.numeric),
                      IconButton(
                        tooltip: 'Hapus rakitan ${b.nama}',
                        icon: const Icon(Icons.delete_outline,
                            size: RgSize.iconMd, color: RgColors.danger),
                        onPressed: () => repo.hapus(b.nama),
                      ),
                    ],
                  ),
                  onTap: () {
                    prov.muatRakitan(b.config);
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
    );
  }
}
