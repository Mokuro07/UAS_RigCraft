import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/component_repository.dart';
import '../providers/configurator_provider.dart';
import '../theme/design_tokens.dart';
import '../utils/currency_formatter.dart';
import '../widgets/visual.dart';

/// Daftar seluruh rakitan yang disimpan pengguna.
class RakitanScreen extends StatelessWidget {
  const RakitanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ComponentRepository>();
    final prov = context.read<ConfiguratorProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Rakitan Tersimpan'),
      ),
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
                        icon: Icon(
                          Icons.delete_outline,
                          size: RgSize.iconMd,
                          color: RgColors.danger,
                        ),
                        onPressed: () => repo.hapus(b.nama),
                      ),
                    ],
                  ),
                  onTap: () {
                    prov.muatRakitan(b.config);
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('«${b.nama}» dimuat.')),
                    );
                  },
                );
              },
            ),
    );
  }
}
