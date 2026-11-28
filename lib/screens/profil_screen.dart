import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/component_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/configurator_provider.dart';
import '../theme/design_tokens.dart';
import 'bundle_screen.dart';
import 'jelajah_screen.dart';

/// Profil pengguna dan pintu keluar.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final repo = context.watch<ComponentRepository>();
    final inisial = auth.nama.isEmpty
        ? '?'
        : auth.nama.trim().split(' ').take(2).map((e) => e[0]).join().toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(RgSpace.s4),
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: RgColors.surfaceRaised,
                  shape: BoxShape.circle,
                  border: Border.all(color: RgColors.border),
                ),
                child: Text(inisial, style: RgType.subtitle),
              ),
              const SizedBox(width: RgSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(auth.nama.isEmpty ? 'Tamu' : auth.nama,
                        style: RgType.subtitle),
                    Text(auth.peran.label.toUpperCase(), style: RgType.overline),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: RgSpace.s5),
          const Divider(height: 1),
          _Baris(
            ikon: Icons.memory_outlined,
            label: 'Komponen di katalog',
            nilai: '${repo.semua.length}',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const JelajahScreen()),
            ),
          ),
          _Baris(
            ikon: Icons.layers_outlined,
            label: 'Bundle siap pakai',
            nilai: '${repo.bundles.length}',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BundleScreen()),
            ),
          ),
          _Baris(
            ikon: Icons.info_outline,
            label: 'Tentang aplikasi',
            onTap: () => _tentang(context, repo),
          ),
          _Baris(
            ikon: Icons.menu_book_outlined,
            label: 'Bantuan & istilah',
            onTap: () => _istilah(context),
          ),
          if (auth.admin)
            _Baris(
              ikon: Icons.restart_alt,
              label: 'Atur ulang katalog',
              onTap: () => _aturUlang(context, repo),
            ),
          const Divider(height: 1),
          const SizedBox(height: RgSpace.s2),
          InkWell(
            onTap: () {
              context.read<AuthProvider>().keluar();
              context.read<ConfiguratorProvider>().bersihkan();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  const Icon(Icons.logout, size: RgSize.iconMd,
                      color: RgColors.danger),
                  const SizedBox(width: RgSpace.s3),
                  Text('Keluar',
                      style: RgType.label.copyWith(color: RgColors.danger)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _tentang(BuildContext context, ComponentRepository repo) {
    final meta = repo.meta;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tentang RigCraft'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'RigCraft membantu menyusun rakitan komputer dan memeriksa '
                'kecocokan antar komponen. Setiap penolakan disertai alasan '
                'dan saran pengganti.',
                style: RgType.caption,
              ),
              const SizedBox(height: RgSpace.s3),
              const Divider(height: 1),
              const SizedBox(height: RgSpace.s3),
              Text('SUMBER DATA', style: RgType.overline),
              const SizedBox(height: 6),
              Text(
                'Spesifikasi komponen berasal dari dataset publik Kaggle '
                '(PC Builder Parts Dataset 2026, CC BY 4.0, TechFuelHQ) dan '
                'Computer Components Dataset.',
                style: RgType.caption,
              ),
              const SizedBox(height: RgSpace.s2),
              Text(
                'Harga diambil dari PC Component Prices Comparison dan '
                'dikonversi ke Rupiah'
                '${meta['kurs'] != null ? ' pada kurs ${meta['kurs']}' : ''}. '
                'Sebagian harga memakai median kategori dan ditandai di data.',
                style: RgType.caption,
              ),
              if (meta['dibuatPada'] != null) ...[
                const SizedBox(height: RgSpace.s2),
                Text('Katalog dibuat: ${meta['dibuatPada']}',
                    style: RgType.caption),
              ],
            ],
          ),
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

  void _istilah(BuildContext context) {
    const daftar = [
      ('Socket', 'Bentuk kaki prosesor. Prosesor dan motherboard harus sama soketnya.'),
      ('TDP', 'Perkiraan panas yang dilepas komponen, dalam watt.'),
      ('DDR4 / DDR5', 'Jenis memori. Tidak bisa saling tukar.'),
      ('AIO', 'Pendingin cair berpompa dengan radiator.'),
      ('Form factor', 'Ukuran motherboard: ATX, mATX, atau ITX.'),
      ('PSU', 'Catu daya. Wattnya harus cukup untuk seluruh komponen.'),
    ];
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Istilah teknis'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (istilah, arti) in daftar) ...[
                Text(istilah, style: RgType.label),
                const SizedBox(height: 2),
                Text(arti, style: RgType.caption),
                const SizedBox(height: RgSpace.s3),
              ],
            ],
          ),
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

  Future<void> _aturUlang(BuildContext context, ComponentRepository repo) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Atur ulang katalog?'),
        content: const Text(
          'Seluruh perubahan admin akan dihapus dan katalog kembali ke kondisi '
          'bawaan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Atur ulang',
                style: TextStyle(color: RgColors.danger)),
          ),
        ],
      ),
    );
    if (ya == true) await repo.aturUlang();
  }
}

class _Baris extends StatelessWidget {
  const _Baris({
    required this.ikon,
    required this.label,
    this.nilai,
    this.onTap,
  });

  final IconData ikon;
  final String label;
  final String? nilai;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: RgColors.border)),
        ),
        child: Row(
          children: [
            Icon(ikon, size: RgSize.iconMd, color: RgColors.textSecondary),
            const SizedBox(width: RgSpace.s3),
            Expanded(child: Text(label, style: RgType.body)),
            if (nilai != null)
              Text(nilai!, style: RgType.numeric.copyWith(
                color: RgColors.textSecondary,
              )),
            if (onTap != null)
              const Icon(Icons.chevron_right,
                  size: RgSize.iconMd, color: RgColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
