import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/component_repository.dart';
import '../models/build_config.dart';
import '../models/bundle.dart';
import '../models/pc_component.dart';
import '../providers/configurator_provider.dart';
import '../theme/design_tokens.dart';
import '../utils/currency_formatter.dart';
import '../widgets/visual.dart';

/// Daftar rakitan siap pakai yang disusun admin.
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

    return Scaffold(
      appBar: AppBar(title: const Text('Siap Pakai')),
      body: semua.isEmpty
          ? const KeadaanKosong(
              ikon: Icons.inventory_2_outlined,
              judul: 'Belum ada bundle',
              pesan: 'Admin belum menambahkan rakitan siap pakai.',
            )
          : Column(
              children: [
                SizedBox(
                  height: 52,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: RgSpace.s4,
                      vertical: RgSpace.s2,
                    ),
                    itemCount: kategori.length,
                    separatorBuilder: (_, _) => const SizedBox(width: RgSpace.s2),
                    itemBuilder: (ctx, i) {
                      final k = kategori[i];
                      final aktif = k == _kategori;
                      return Semantics(
                        selected: aktif,
                        button: true,
                        child: Material(
                          color: aktif ? RgColors.accent : Colors.transparent,
                          borderRadius: BorderRadius.circular(RgRadius.xs),
                          child: InkWell(
                            onTap: () => setState(() => _kategori = k),
                            borderRadius: BorderRadius.circular(RgRadius.xs),
                            child: Container(
                              height: RgSize.chipHeight,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(RgRadius.xs),
                              border: Border.all(
                                  color: aktif
                                      ? RgColors.accent
                                      : RgColors.borderStrong,
                                ),
                              ),
                              child: Center(
                                widthFactor: 1,
                                child: Text(
                                  k,
                                  maxLines: 1,
                                  style: RgType.label.copyWith(
                                    color: aktif
                                        ? RgColors.onAccent
                                        : RgColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(RgSpace.s4),
                    itemCount: tampil.length,
                    separatorBuilder: (_, _) => const SizedBox(height: RgSpace.s3),
                    itemBuilder: (ctx, i) => _KartuBundle(
                      bundle: tampil[i],
                      katalog: repo.semua,
                      onTap: () => _bukaDetail(ctx, tampil[i], repo),
                    ),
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
    return Material(
      color: RgColors.surface,
      borderRadius: BorderRadius.circular(RgRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RgRadius.sm),
        child: Container(
          constraints: const BoxConstraints(minHeight: 132),
          padding: const EdgeInsets.all(RgSpace.s4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(RgRadius.sm),
            border: Border.all(color: RgColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(bundle.kategori.toUpperCase(), style: RgType.overline),
              const SizedBox(height: 6),
              Text(
                bundle.nama,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: RgType.subtitle,
              ),
              const SizedBox(height: 4),
              Text(
                bundle.deskripsi,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: RgType.caption,
              ),
              const SizedBox(height: RgSpace.s3),
              Row(
                children: [
                  Expanded(child: Text(Fmt.rupiah(total), style: RgType.numeric)),
                  Text('$jumlah komponen', style: RgType.caption),
                  const SizedBox(width: RgSpace.s2),
                  const Icon(Icons.chevron_right,
                      size: RgSize.iconMd, color: RgColors.textSecondary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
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
      decoration: const BoxDecoration(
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
                  Text(bundle.kategori.toUpperCase(), style: RgType.overline),
                  const SizedBox(height: 4),
                  Text(bundle.nama, style: RgType.title),
                  const SizedBox(height: 6),
                  Text(bundle.deskripsi, style: RgType.caption),
                  const SizedBox(height: RgSpace.s4),
                  const Divider(height: 1),
                  for (final k in komponen)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          GambarKomponen(komponen: k, ukuran: RgSize.photoPlateSmall),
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
                          Text(Fmt.rupiah(k.harga), style: RgType.numeric),
                        ],
                      ),
                    ),
                  if (hilang.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: RgSpace.s3),
                      child: KotakPesan(
                        pesan: '${hilang.length} komponen sudah dihapus dari '
                            'katalog dan tidak ikut dimuat.',
                        jenis: JenisPesan.peringatan,
                      ),
                    ),
                  const SizedBox(height: RgSpace.s4),
                  Row(
                    children: [
                      Expanded(child: Text('TOTAL', style: RgType.overline)),
                      Text(
                        Fmt.rupiah(bundle.totalHarga(repo.semua)),
                        style: RgType.numericLg,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(RgSpace.s4),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: RgColors.border)),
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

    prov.muatRakitan(BuildConfig(
      mode: BuildMode.casingFirst,
      casing: ambil(ComponentType.casing),
      cpu: ambil(ComponentType.cpu),
      motherboard: ambil(ComponentType.motherboard),
      gpu: ambil(ComponentType.gpu),
      cooler: ambil(ComponentType.cooler),
      ram: [
        if (ambil(ComponentType.ram) != null) ambil(ComponentType.ram)!,
      ],
      storage: [
        if (ambil(ComponentType.storage) != null) ambil(ComponentType.storage)!,
      ],
      psu: ambil(ComponentType.psu),
    ));

    if (context.mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bundle «${bundle.nama}» dimuat.')),
      );
    }
  }
}
