import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/component_repository.dart';
import '../providers/auth_provider.dart';
import '../providers/configurator_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/design_tokens.dart';
import '../widgets/gradient_card.dart';
import '../widgets/mascot_bubble.dart';
import '../widgets/pill_badge.dart';
import '../widgets/pressable.dart';
import 'bundle_screen.dart';
import 'jelajah_screen.dart';

/// Profil pengguna dan pintu keluar.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final repo = context.watch<ComponentRepository>();
    final TemaProvider? tema = context.watch<TemaProvider?>();
    final gelap = tema?.gelap ?? false;
    final inisial = auth.nama.isEmpty
        ? '?'
        : auth.nama
              .trim()
              .split(' ')
              .take(2)
              .map((e) => e[0])
              .join()
              .toUpperCase();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            RgSpace.gutter,
            RgSpace.s3,
            RgSpace.gutter,
            RgSpace.s7,
          ),
          children: [
            Text('Profil', style: RgType.title),
            const SizedBox(height: 2),
            Text('Akun dan pengaturan aplikasi', style: RgType.caption),
            const SizedBox(height: RgSpace.s4),

            // ------------------------------------------------ kartu identitas
            GradientCard(
              gradien: RgColors.gradientPrimary,
              radius: AppRadius.xl,
              padding: const EdgeInsets.all(20),
              bayangan: AppShadows.glowPrimary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          inisial,
                          style: RgType.title.copyWith(color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              auth.nama.isEmpty ? 'Tamu' : auth.nama,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RgType.subtitle.copyWith(
                                fontSize: 19,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            PillBadge(
                              label: auth.peran.label.toUpperCase(),
                              warna: AppColorsLight.primaryStrong,
                              latar: Colors.white.withValues(alpha: 0.95),
                              ikon: auth.admin
                                  ? Icons.shield_rounded
                                  : Icons.person_rounded,
                            ),
                          ],
                        ),
                      ),
                      const MaskotRigCraft(ukuran: 46),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _Stat(
                          label: 'Komponen',
                          nilai: '${repo.semua.length}',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const JelajahScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Stat(
                          label: 'Bundle',
                          nilai: '${repo.bundles.length}',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const BundleScreen(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: RgSpace.s5),
            Text('Pengaturan', style: RgType.subtitle.copyWith(fontSize: 16)),
            const SizedBox(height: RgSpace.s3),
            _KartuBaris(
              ikon: Icons.memory_rounded,
              warna: RgColors.kategori('cpu').$2,
              latar: RgColors.kategori('cpu').$1,
              label: 'Komponen di katalog',
              nilai: '${repo.semua.length}',
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const JelajahScreen())),
            ),
            _KartuBaris(
              ikon: Icons.inventory_2_rounded,
              warna: RgColors.kategori('casing').$2,
              latar: RgColors.kategori('casing').$1,
              label: 'Bundle siap pakai',
              nilai: '${repo.bundles.length}',
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const BundleScreen())),
            ),
            _KartuBaris(
              ikon: Icons.info_rounded,
              warna: RgColors.kategori('cooler').$2,
              latar: RgColors.kategori('cooler').$1,
              label: 'Tentang aplikasi',
              onTap: () => _tentang(context, repo),
            ),
            _KartuBaris(
              ikon: Icons.menu_book_rounded,
              warna: RgColors.accent,
              latar: RgColors.accentTint,
              label: 'Bantuan & istilah',
              onTap: () => _istilah(context),
            ),
            _KartuBaris(
              ikon: gelap ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              warna: RgColors.brandDeep,
              latar: RgColors.brandTint,
              label: 'Mode gelap',
              jejak: Switch(
                value: gelap,
                onChanged: tema == null ? null : (v) => tema.atur(v),
              ),
              onTap: tema?.balik,
            ),
            if (auth.admin)
              _KartuBaris(
                ikon: Icons.restart_alt_rounded,
                warna: RgColors.danger,
                latar: RgColors.dangerTint,
                label: 'Atur ulang katalog',
                onTap: () => _aturUlang(context, repo),
              ),

            const SizedBox(height: RgSpace.s5),
            Pressable(
              onTap: () {
                context.read<AuthProvider>().keluar();
                context.read<ConfiguratorProvider>().bersihkan();
              },
              child: Container(
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: RgColors.dangerTint,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      size: RgSize.iconMd,
                      color: RgColors.danger,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Keluar',
                      style: RgType.label.copyWith(color: RgColors.danger),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
              Text(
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
                Text(
                  'Katalog dibuat: ${meta['dibuatPada']}',
                  style: RgType.caption,
                ),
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
      (
        'Socket',
        'Bentuk kaki prosesor. Prosesor dan motherboard harus sama soketnya.',
      ),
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

  Future<void> _aturUlang(
    BuildContext context,
    ComponentRepository repo,
  ) async {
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
            child: Text('Atur ulang', style: TextStyle(color: RgColors.danger)),
          ),
        ],
      ),
    );
    if (ya == true) await repo.aturUlang();
  }
}

/// Kotak statistik kecil di dalam kartu identitas.
class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.nilai, this.onTap});

  final String label;
  final String nilai;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(AppRadius.xs),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              nilai,
              style: RgType.numericLg.copyWith(
                fontSize: 20,
                color: AppColorsLight.primary,
              ),
            ),
            Text(
              label,
              style: RgType.micro.copyWith(
                color: AppColorsLight.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris pengaturan berbentuk kartu putih dengan ikon pastel.
class _KartuBaris extends StatelessWidget {
  const _KartuBaris({
    required this.ikon,
    required this.warna,
    required this.latar,
    required this.label,
    this.nilai,
    this.jejak,
    this.onTap,
  });

  final IconData ikon;
  final Color warna;
  final Color latar;
  final String label;
  final String? nilai;

  /// Widget di ujung kanan (mis. Switch). Menggantikan chevron.
  final Widget? jejak;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: RgSpace.s2),
      child: Pressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: RgColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: latar,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Icon(ikon, size: 20, color: warna),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: RgType.label)),
              if (nilai != null)
                PillBadge(label: nilai!, warna: warna, latar: latar),
              if (jejak != null)
                jejak!
              else if (onTap != null) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: RgColors.textDisabled,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
