import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/component_repository.dart';
import 'admin_bundle_builder_screen.dart';
import '../../models/bundle.dart';
import '../../theme/design_tokens.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/visual.dart';

/// Daftar bundle yang dapat diubah dan dihapus admin.
class AdminBundleScreen extends StatelessWidget {
  const AdminBundleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ComponentRepository>();
    final bundles = repo.bundles;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bundle'),
        actions: [
          IconButton(
            tooltip: 'Tambah bundle',
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AdminBundleBuilderScreen(),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: bundles.isEmpty
          ? KeadaanKosong(
              ikon: Icons.layers_outlined,
              judul: 'Belum ada bundle',
              pesan:
                  'Bundle adalah rakitan siap pakai yang tampil ke pengguna.',
              aksi: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminBundleBuilderScreen(),
                  ),
                ),
                child: const Text('Tambah bundle'),
              ),
            )
          : ListView.separated(
              itemCount: bundles.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (ctx, i) {
                final b = bundles[i];
                final hilang = b.idHilang(repo.semua).length;
                return SizedBox(
                  height: 80,
                  child: Row(
                    children: [
                      const SizedBox(width: RgSpace.s4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              b.nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RgType.label,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${b.kategori} · ${b.komponenIds.length} komponen'
                              '${hilang > 0 ? ' · $hilang hilang' : ''}',
                              style: RgType.caption.copyWith(
                                color: hilang > 0 ? RgColors.warning : null,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              Fmt.rupiah(b.totalHarga(repo.semua)),
                              style: RgType.numeric.copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Ubah bundle ${b.nama}',
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: RgSize.iconMd,
                        ),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AdminBundleBuilderScreen(awal: b),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus bundle ${b.nama}',
                        icon: Icon(
                          Icons.delete_outline,
                          size: RgSize.iconMd,
                          color: RgColors.danger,
                        ),
                        onPressed: () => _hapus(context, repo, b),
                      ),
                      const SizedBox(width: 4),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Future<void> _hapus(
    BuildContext context,
    ComponentRepository repo,
    Bundle b,
  ) async {
    final ya = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus bundle?'),
        content: Text(
          '«${b.nama}» akan dihapus dari daftar siap pakai. Tindakan ini tidak '
          'bisa dibatalkan.',
          style: RgType.caption,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: RgColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true) return;
    await repo.hapusBundle(b.id);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('«${b.nama}» dihapus.')));
    }
  }
}
