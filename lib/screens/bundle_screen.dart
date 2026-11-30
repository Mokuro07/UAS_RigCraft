import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../data/component_repository.dart';
import '../models/build_config.dart';
import '../models/bundle.dart';
import '../models/pc_component.dart';
import '../providers/configurator_provider.dart';
import '../theme/app_radius.dart';
import '../theme/app_shadows.dart';
import '../theme/design_tokens.dart';
import '../utils/currency_formatter.dart';
import '../widgets/gradient_card.dart';
import '../widgets/pill_badge.dart';
import '../widgets/pressable.dart';
import '../widgets/visual.dart';

/// Daftar rakitan siap pakai yang disusun admin.
///
/// Logika tidak berubah: saringan kategori, ambil bundle, dan pemuatan ke
/// configurator tetap memakai provider yang sama.
class BundleScreen extends StatefulWidget {
  const BundleScreen({super.key});

  @override
  State<BundleScreen> createState() => _BundleScreenState();
}

class _BundleScreenState extends State<BundleScreen> {
  String _kategori = 'Semua';

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ComponentRepository>();
    final semua = repo.bundles;
    final kategori = <String>{
      'Semua',
      for (final b in semua)
        if (b.kategori.isNotEmpty) b.kategori,
    }.toList();
    final tampil = _kategori == 'Semua'
        ? semua
        : semua.where((b) => b.kategori == _kategori).toList();
    final reduksi = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 74,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Siap Pakai', style: RgType.title),
            const SizedBox(height: 2),
            Text('Rakitan siap pakai dari admin', style: RgType.caption),
          ],
        ),
      ),
      body: semua.isEmpty
          ? const KeadaanKosong(
              ikon: Icons.inventory_2_rounded,
              judul: 'Belum ada bundle',
              pesan: 'Admin belum menambahkan rakitan siap pakai.',
            )
          : Column(
              children: [
                SizedBox(
                  height: 54,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: RgSpace.s4,
                      vertical: RgSpace.s2,
                    ),
                    itemCount: kategori.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: RgSpace.s2),
                    itemBuilder: (ctx, i) {
                      final k = kategori[i];
                      return _PilKategori(
                        label: k,
                        aktif: k == _kategori,
                        onTap: () => setState(() => _kategori = k),
                      );
                    },
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      RgSpace.s4,
                      RgSpace.s3,
                      RgSpace.s4,
                      RgSpace.s7,
                    ),
                    itemCount: tampil.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: RgSpace.s3),
                    itemBuilder: (ctx, i) {
                      final kartu = _KartuBundle(
                        bundle: tampil[i],
                        katalog: repo.semua,
                        onTap: () => _bukaDetail(ctx, tampil[i], repo),
                      );
                      return reduksi
                          ? kartu
                          : kartu
                                .animate(delay: (40 * i).ms)
                                .fadeIn(duration: 300.ms)
                                .slideY(
                                  begin: 0.08,
                                  end: 0,
                                  curve: Curves.easeOutCubic,
                                );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  void _bukaDetail(BuildContext context, Bundle b, ComponentRepository repo) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      barrierColor: RgColors.scrim,
      builder: (ctx) => _SheetBundle(bundle: b, repo: repo),
    );
  }
}

/// Pil kategori saring: aktif = gradien biru, tidak aktif = kapsul putih.
class _PilKategori extends StatelessWidget {
  const _PilKategori({
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: aktif,
      button: true,
      child: Pressable(
        onTap: onTap,
        scale: 0.94,
        child: AnimatedContainer(
          duration: RgDur.base,
          curve: Curves.easeOutCubic,
          height: RgSize.chipHeight,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: aktif
                ? LinearGradient(
                    colors: RgColors.gradientPrimary,
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            color: aktif ? null : RgColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            boxShadow: aktif ? AppShadows.glowPrimary : AppShadows.card,
          ),
          child: Text(
            label,
            maxLines: 1,
            style: RgType.label.copyWith(
              color: aktif ? Colors.white : RgColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _KartuBundle extends StatelessWidget {
  const _KartuBundle({
    required this.bundle,
    required this.katalog,
    required this.onTap,
  });

  final Bundle bundle;
  final List<PcComponent> katalog;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = bundle.totalHarga(katalog);
    final jumlah = bundle.komponenIds.length;
    final (latar, aksen) = RgColors.kategori(bundle.kategori.toLowerCase());

    return Pressable(
      onTap: onTap,
      child: GradientCard(
        warna: RgColors.surface,
        bayangan: AppShadows.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FotoRakitan(foto: _cariFoto(bundle, katalog), warna: aksen),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (bundle.kategori.isNotEmpty)
                        Text(
                          bundle.kategori.toUpperCase(),
                          style: RgType.overline.copyWith(color: aksen),
                        ),
                      Text(
                        bundle.nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RgType.subtitle.copyWith(fontSize: 16),
                      ),
                    ],
                  ),
                ),
                PillBadge(
                  label: '$jumlah komponen',
                  warna: RgColors.accent,
                  latar: RgColors.accentTint,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              bundle.deskripsi,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: RgType.caption,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    Fmt.rupiah(total),
                    style: RgType.numericLg.copyWith(fontSize: 19),
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: RgColors.accentTint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: RgColors.accent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Foto yang paling membedakan satu rakitan dari yang lain: kartu grafis
/// (tiap bundle beda GPU), lalu casing, karena semua bundle memakai casing
/// yang sama.
PcComponent? _cariFoto(Bundle bundle, List<PcComponent> katalog) {
  PcComponent? cari(ComponentType t) {
    for (final id in bundle.komponenIds) {
      for (final k in katalog) {
        if (k.id == id && k.type == t) return k;
      }
    }
    return null;
  }

  return cari(ComponentType.gpu) ?? cari(ComponentType.casing);
}

/// Gambar rakitan: ilustrasi menara PC (selalu tampil) dengan foto komponen
/// sebagai lapisan atas bila asetnya tersedia.
class _FotoRakitan extends StatelessWidget {
  const _FotoRakitan({required this.foto, required this.warna});

  final PcComponent? foto;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: RgColors.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: RgColors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xs),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: CustomPaint(painter: _MenaraPc(warna: warna)),
              ),
              if (foto != null)
                Padding(
                  padding: const EdgeInsets.all(2),
                  child: Image.asset(
                    foto!.imageAsset ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ilustrasi menara PC sederhana: bodi, panel kaca, dua kipas, dan lampu.
class _MenaraPc extends CustomPainter {
  const _MenaraPc({required this.warna});

  final Color warna;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final badan = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.02, w * 0.60, h * 0.96),
      Radius.circular(w * 0.10),
    );
    canvas.drawRRect(badan, Paint()..color = warna.withValues(alpha: 0.16));
    canvas.drawRRect(
      badan,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = warna.withValues(alpha: 0.55),
    );

    // panel kaca
    final kaca = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.26, h * 0.10, w * 0.34, h * 0.70),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(kaca, Paint()..color = warna.withValues(alpha: 0.10));

    // kipas
    for (final y in [0.24, 0.46, 0.66]) {
      canvas.drawCircle(
        Offset(w * 0.43, h * y),
        w * 0.075,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = warna,
      );
    }

    // lampu daya + strip
    canvas.drawCircle(
      Offset(w * 0.70, h * 0.10),
      w * 0.035,
      Paint()..color = warna,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.64, h * 0.18, w * 0.10, h * 0.52),
        Radius.circular(w * 0.05),
      ),
      Paint()..color = warna.withValues(alpha: 0.25),
    );
  }

  @override
  bool shouldRepaint(covariant _MenaraPc old) => old.warna != warna;
}

class _SheetBundle extends StatelessWidget {
  const _SheetBundle({required this.bundle, required this.repo});

  final Bundle bundle;
  final ComponentRepository repo;

  @override
  Widget build(BuildContext context) {
    final tinggi = MediaQuery.of(context).size.height;
    final komponen = [
      for (final id in bundle.komponenIds)
        if (repo.byId(id) != null) repo.byId(id)!,
    ];
    final hilang = bundle.idHilang(repo.semua);

    return Container(
      constraints: BoxConstraints(maxHeight: tinggi * 0.85),
      decoration: BoxDecoration(
        color: RgColors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.md),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: RgColors.borderStrong,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(RgSpace.s5),
                children: [
                  if (bundle.kategori.isNotEmpty)
                    PillBadge(
                      label: bundle.kategori,
                      warna: RgColors.accent,
                      latar: RgColors.accentTint,
                    ),
                  const SizedBox(height: 10),
                  Text(bundle.nama, style: RgType.title),
                  const SizedBox(height: 6),
                  Text(bundle.deskripsi, style: RgType.caption),
                  const SizedBox(height: RgSpace.s5),
                  for (final k in komponen)
                    Padding(
                      padding: const EdgeInsets.only(bottom: RgSpace.s2),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: RgColors.bg,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Row(
                          children: [
                            GambarKomponen(
                              komponen: k,
                              ukuran: RgSize.photoPlateSmall,
                              radius: AppRadius.xs - 4,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    k.nama,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: RgType.label.copyWith(fontSize: 13),
                                  ),
                                  Text(k.type.label, style: RgType.caption),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(Fmt.rupiah(k.harga), style: RgType.numeric),
                          ],
                        ),
                      ),
                    ),
                  if (hilang.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: RgSpace.s2),
                      child: KotakPesan(
                        pesan:
                            '${hilang.length} komponen sudah dihapus dari '
                            'katalog dan tidak ikut dimuat.',
                        jenis: JenisPesan.peringatan,
                      ),
                    ),
                  const SizedBox(height: RgSpace.s4),
                  Container(
                    padding: const EdgeInsets.all(RgSpace.s4),
                    decoration: BoxDecoration(
                      color: RgColors.accentTint,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Total bundle',
                            style: RgType.label.copyWith(
                              color: RgColors.accent,
                            ),
                          ),
                        ),
                        Text(
                          Fmt.rupiah(bundle.totalHarga(repo.semua)),
                          style: RgType.numericLg.copyWith(
                            fontSize: 20,
                            color: RgColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                RgSpace.s5,
                RgSpace.s3,
                RgSpace.s5,
                RgSpace.s5,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: komponen.isEmpty
                      ? null
                      : () => _pakai(context, komponen),
                  child: const Text('Pakai bundle ini'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pakai(BuildContext context, List<PcComponent> komponen) async {
    final prov = context.read<ConfiguratorProvider>();
    if (prov.config.jumlahTerpilih > 0) {
      final ya = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Ganti rakitan aktif?'),
          content: const Text(
            'Rakitan yang sedang disusun akan diganti oleh isi bundle ini.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Ganti'),
            ),
          ],
        ),
      );
      if (ya != true) return;
    }

    PcComponent? ambil(ComponentType t) {
      for (final k in komponen) {
        if (k.type == t) return k;
      }
      return null;
    }

    prov.muatRakitan(
      BuildConfig(
        mode: BuildMode.casingFirst,
        casing: ambil(ComponentType.casing),
        cpu: ambil(ComponentType.cpu),
        motherboard: ambil(ComponentType.motherboard),
        gpu: ambil(ComponentType.gpu),
        cooler: ambil(ComponentType.cooler),
        ram: [if (ambil(ComponentType.ram) != null) ambil(ComponentType.ram)!],
        storage: [
          if (ambil(ComponentType.storage) != null)
            ambil(ComponentType.storage)!,
        ],
        psu: ambil(ComponentType.psu),
      ),
    );

    if (context.mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bundle «${bundle.nama}» dimuat.')),
      );
    }
  }
}
