import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../data/component_repository.dart';
import '../models/build_config.dart';
import '../models/constraint_result.dart';
import '../models/pc_component.dart';
import '../providers/auth_provider.dart';
import '../providers/configurator_provider.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/design_tokens.dart';
import '../utils/currency_formatter.dart';
import '../widgets/category_tile.dart';
import '../widgets/gradient_card.dart';
import '../widgets/mascot_bubble.dart';
import '../widgets/pill_badge.dart';
import '../widgets/primary_button.dart';
import '../widgets/pressable.dart';
import '../widgets/section_header.dart';
import '../widgets/status_chip.dart';
import '../widgets/visual.dart';
import 'bundle_screen.dart';
import 'kerangka.dart';
import 'jelajah_screen.dart';
import 'penyusun_screen.dart';
import 'rakitan_screen.dart';

/// Beranda pengguna — tema "Friendly Tech Playground".
///
/// Logika tidak berubah: hanya membaca provider yang sama dan memanggil aksi
/// yang sama. Seluruh nilai visual diambil dari design system.
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final prov = context.watch<ConfiguratorProvider>();
    final repo = context.watch<ComponentRepository>();
    final config = prov.config;
    final adaIsi = config.jumlahTerpilih > 0;
    final nama = auth.nama.isEmpty ? 'Guest' : auth.nama;
    final reduksi = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    int i = 0;
    Widget muncul(Widget anak, {int langkah = 1}) => reduksi
        ? anak
        : anak
              .animate(delay: (45 * (i++)).ms)
              .fadeIn(duration: 320.ms)
              .slideY(begin: 0.10, end: 0, curve: Curves.easeOutCubic);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            muncul(_Header(nama: nama)),

            const SizedBox(height: 20),
            muncul(adaIsi ? _KartuHero(prov: prov) : _KartuMulai(prov: prov)),

            const SizedBox(height: 20),
            muncul(_AksiCepat(prov: prov)),

            const SizedBox(height: 26),
            muncul(
              SectionHeader(
                judul: 'Kategori Komponen',
                subjudul: 'Ketuk untuk melihat pilihan',
                aksi: 'Lihat semua',
                ikonAksi: Icons.arrow_forward_rounded,
                onAksi: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const JelajahScreen()),
                ),
              ),
            ),
            muncul(_GridKategori(repo: repo)),

            const SizedBox(height: 26),
            muncul(
              SectionHeader(
                judul: 'Rakitan Yang Tersimpan',
                subjudul: repo.riwayat.isEmpty
                    ? 'Belum ada rakitan yang kamu simpan.'
                    : '${repo.riwayat.length} rakitan tersimpan.',
              ),
            ),
            muncul(_KartuTersimpan(repo: repo)),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- header

class _Header extends StatelessWidget {
  const _Header({required this.nama});

  final String nama;

  @override
  Widget build(BuildContext context) {
    final inisial = nama.trim().isEmpty
        ? '?'
        : nama.trim().split(' ').take(2).map((e) => e[0]).join().toUpperCase();
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      'Halo, $nama!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RgType.title.copyWith(fontSize: 23),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Emoji 👋 diganti ikon supaya tidak pernah tampil sebagai
                  // kotak kosong di platform tanpa font emoji.
                  Icon(
                    Icons.waving_hand_rounded,
                    size: 22,
                    color: RgColors.brand,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text('Siap rakit PC impianmu hari ini?', style: RgType.caption),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: RgColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            boxShadow: AppShadows.card,
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Jelajah komponen',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.search, size: 22),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const JelajahScreen()),
                ),
              ),
              const SizedBox(width: 2),
              Pressable(
                key: const Key('avatar-profil'),
                onTap: () => NavScope.maybeOf(context)?.buka('Profil'),
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: RgColors.gradientPrimary,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: RgColors.surface.withValues(alpha: 0.9),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    inisial,
                    style: RgType.label.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ----------------------------------------------------------- hero (aktif)

class _KartuHero extends StatelessWidget {
  const _KartuHero({required this.prov});

  final ConfiguratorProvider prov;

  @override
  Widget build(BuildContext context) {
    final c = prov.config;
    final status = prov.statusKeseluruhan;
    final siap = status == CompatStatus.kompatibel;
    final pesan = siap
        ? 'Rakitanmu sudah lolos pemeriksaan, tinggal lanjut!'
        : prov.catatanRingkas;

    return GradientCard(
      gradien: RgColors.gradientPrimary,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(20),
      bayangan: AppShadows.glowPrimary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const PillBadge(
                          label: 'Rakitan aktif',
                          ikon: Icons.bolt_rounded,
                          padat: true,
                          warna: Colors.white,
                          latar: Color(0x33FFFFFF),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            c.mode.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RgType.caption.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Total rakitan',
                      style: RgType.caption.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    _HargaBesar(nilai: prov.totalHarga),
                    if (c.budget != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'dari anggaran ${Fmt.rupiahRingkas(c.budget!)}',
                        style: RgType.caption.copyWith(color: Colors.white),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Maskot di sisi kanan hero.
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: MaskotRigCraft(ukuran: 62),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SegmenProgres(jumlah: c.jumlahTerpilih, total: c.jumlahWajib),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${c.jumlahTerpilih}/${c.jumlahWajib} komponen terpasang',
                style: RgType.micro.copyWith(color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 14),
          MascotBubble(
            pesan: pesan,
            pakaiAvatar: false,
            warnaGelembung: Colors.white.withValues(alpha: 0.16),
            warnaTeks: Colors.white,
          ),
          const SizedBox(height: 10),
          StatusChip(
            status: status,
            padat: false,
            warna: Colors.white,
            latar: Colors.white.withValues(alpha: 0.24),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Lanjut merakit',
            ikon: Icons.handyman_rounded,
            onPressed: () => bukaRakit(context, const PenyusunScreen()),
          ),
        ],
      ),
    );
  }
}

/// Harga dengan animasi hitung-naik dan angka tabular.
class _HargaBesar extends StatelessWidget {
  const _HargaBesar({required this.nilai});

  final int nilai;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: nilai.toDouble()),
      duration: RgDur.slow + const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Text(
        Fmt.rupiah(v.round()),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: RgType.numericLg.copyWith(
          fontSize: 30,
          height: 1.1,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Bilah kemajuan bersegmen warna-warni.
class _SegmenProgres extends StatelessWidget {
  const _SegmenProgres({required this.jumlah, required this.total});

  final int jumlah;
  final int total;

  @override
  Widget build(BuildContext context) {
    final n = total <= 0 ? 1 : total;
    final isi = jumlah.clamp(0, n);
    return Row(
      children: [
        for (var i = 0; i < n; i++)
          Expanded(
            child: AnimatedContainer(
              duration: RgDur.base,
              curve: Curves.easeOutCubic,
              height: 8,
              margin: EdgeInsets.only(right: i == n - 1 ? 0 : 4),
              decoration: BoxDecoration(
                color: i < isi
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------------- hero (belum ada)

class _KartuMulai extends StatelessWidget {
  const _KartuMulai({required this.prov});

  final ConfiguratorProvider prov;

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      gradien: RgColors.gradientPrimary,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(20),
      bayangan: AppShadows.glowPrimary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PillBadge(
                      label: 'Belum ada rakitan',
                      ikon: Icons.auto_awesome_rounded,
                      padat: true,
                      warna: Colors.white,
                      latar: Color(0x33FFFFFF),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Yuk mulai rakit\nPC pertamamu',
                      style: RgType.title.copyWith(
                        fontSize: 24,
                        color: Colors.white,
                        height: 1.18,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Mulai dari anggaran dan kebutuhan, atau pilih casing '
                      'lebih dulu bila sudah ada bentuk yang diincar.',
                      style: RgType.caption.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: MaskotRigCraft(ukuran: 66),
              ),
            ],
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Mulai rakit',
            ikon: Icons.rocket_launch_rounded,
            onPressed: () => bukaRakit(context, const PenyusunScreen()),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ aksi cepat

class _AksiCepat extends StatelessWidget {
  const _AksiCepat({required this.prov});

  final ConfiguratorProvider prov;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _KartuAksi(
            judul: 'Rakit PC',
            subjudul: 'Susun dari nol',
            ikon: Icons.tune_rounded,
            gradien: RgColors.gradientPrimary,
            bayangan: AppShadows.glowPrimary,
            onTap: () {
              if (context.read<AuthProvider>().tamu) {
                context.read<AuthProvider>().tolakTamu('memulai rakitan');
                return;
              }
              prov.gantiMode(BuildMode.cpuFirst);
              prov.bersihkan();
              bukaRakit(context, const PenyusunScreen());
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _KartuAksi(
            judul: 'Rakitan Bundle',
            subjudul: 'Siap pakai',
            ikon: Icons.inventory_2_rounded,
            gradien: RgColors.gradientBrand,
            bayangan: AppShadows.glowBrand,
            onTap: () => bukaRakit(context, const BundleScreen()),
          ),
        ),
      ],
    );
  }
}

class _KartuAksi extends StatelessWidget {
  const _KartuAksi({
    required this.judul,
    required this.subjudul,
    required this.ikon,
    required this.gradien,
    required this.bayangan,
    required this.onTap,
  });

  final String judul;
  final String subjudul;
  final IconData ikon;
  final List<Color> gradien;
  final List<BoxShadow> bayangan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradien,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: bayangan,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(ikon, size: 32, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              judul,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: RgType.subtitle.copyWith(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subjudul,
              textAlign: TextAlign.center,
              style: RgType.micro.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------- grid kategori

class _GridKategori extends StatelessWidget {
  const _GridKategori({required this.repo});

  final ComponentRepository repo;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        // 2 kolom di layar sempit, 3 kolom di layar lebar.
        final kolom = c.maxWidth >= 560 ? 3 : 2;
        return GridView.count(
          crossAxisCount: kolom,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.06,
          children: [
            for (final t in ComponentType.values)
              CategoryTile(
                tipe: t,
                ikon: ikonTipe(t),
                jumlah: repo.jumlahPerTipe[t] ?? 0,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => JelajahScreen(tipeAwal: t)),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ------------------------------------------------------ rakitan tersimpan

class _KartuTersimpan extends StatelessWidget {
  const _KartuTersimpan({required this.repo});

  final ComponentRepository repo;

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      warna: RgColors.surface,
      bayangan: AppShadows.card,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: RgColors.accentTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.folder_special_rounded,
                  size: 24,
                  color: RgColors.accent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      repo.riwayat.isEmpty
                          ? 'Belum ada rakitan tersimpan'
                          : '${repo.riwayat.length} rakitan tersimpan',
                      style: RgType.label,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Buka untuk melihat rincian lengkap',
                      style: RgType.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Pressable(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const RakitanScreen())),
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: RgColors.gradientPrimary,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                boxShadow: AppShadows.glowPrimary,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Lihat selengkapnya',
                    style: RgType.micro.copyWith(
                      fontSize: 12.5,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Guest yang mencoba memulai rakitan langsung dipulangkan ke layar masuk.
void bukaRakit(BuildContext context, Widget layar) {
  final auth = context.read<AuthProvider>();
  if (auth.tamu) {
    auth.tolakTamu('memulai rakitan');
    return;
  }
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => layar));
}
