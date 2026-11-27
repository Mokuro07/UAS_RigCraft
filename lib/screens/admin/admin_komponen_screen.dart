import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/component_repository.dart';
import '../../models/pc_component.dart';
import '../../theme/design_tokens.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/visual.dart';
import 'admin_form_komponen_screen.dart';

/// Pengelolaan katalog: cari, ubah, hapus, tambah.
class AdminKomponenScreen extends StatefulWidget {
  const AdminKomponenScreen({super.key});

  @override
  State<AdminKomponenScreen> createState() => _AdminKomponenScreenState();
}

class _AdminKomponenScreenState extends State<AdminKomponenScreen> {
  final _cari = TextEditingController();
  String _kueri = '';
  ComponentType? _tipe;

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ComponentRepository>();
    final hasil = repo.cari(_kueri, tipe: _tipe);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Komponen'),
        actions: [
          IconButton(
            tooltip: 'Tambah komponen',
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AdminFormKomponenScreen(),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              RgSpace.s4,
              RgSpace.s3,
              RgSpace.s4,
              0,
            ),
            child: TextField(
              controller: _cari,
              onChanged: (v) => setState(() => _kueri = v),
              textInputAction: TextInputAction.search,
              autocorrect: false,
              style: RgType.body,
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Cari nama komponen',
                prefixIcon: const Icon(Icons.search, size: RgSize.iconMd),
                suffixIcon: _kueri.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.close, size: RgSize.iconMd),
                        onPressed: () {
                          _cari.clear();
                          setState(() => _kueri = '');
                        },
                      ),
              ),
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
                  aktif: _tipe == null,
                  onTap: () => setState(() => _tipe = null),
                ),
                for (final t in ComponentType.values) ...[
                  const SizedBox(width: RgSpace.s2),
                  _Chip(
                    label: t.label,
                    aktif: _tipe == t,
                    onTap: () => setState(() => _tipe = t),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(RgSpace.s4, 0, RgSpace.s4, RgSpace.s2),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('${hasil.length} komponen', style: RgType.caption),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: hasil.isEmpty
                ? KeadaanKosong(
                    ikon: Icons.memory_outlined,
                    judul: 'Tidak ada komponen',
                    pesan: _kueri.isEmpty
                        ? 'Katalog masih kosong.'
                        : 'Tidak ada yang cocok dengan «$_kueri».',
                    aksi: FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminFormKomponenScreen(),
                        ),
                      ),
                      child: const Text('Tambah komponen'),
                    ),
                  )
                : ListView.separated(
                    itemCount: hasil.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (ctx, i) => _Baris(
                      komponen: hasil[i],
                      onUbah: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              AdminFormKomponenScreen(awal: hasil[i]),
                        ),
                      ),
                      onHapus: () => _konfirmasiHapus(ctx, repo, hasil[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _konfirmasiHapus(
    BuildContext context,
    ComponentRepository repo,
    PcComponent k,
  ) async {
    final dipakai = repo.bundles
        .where((b) => b.komponenIds.contains(k.id))
        .map((b) => b.nama)
        .toList();
    final ya = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus komponen?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '«${k.nama}» akan dihapus dari katalog. Tindakan ini tidak bisa '
              'dibatalkan.',
              style: RgType.caption,
            ),
            if (dipakai.isNotEmpty) ...[
              const SizedBox(height: RgSpace.s3),
              Text(
                'Dipakai di ${dipakai.length} bundle (${dipakai.join(', ')}). '
                'Bundle tersebut akan kehilangan komponen ini.',
                style: RgType.caption.copyWith(color: RgColors.warning),
              ),
            ],
          ],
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
    await repo.hapusKomponen(k.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('«${k.nama}» dihapus.')),
      );
    }
  }
}

class _Baris extends StatelessWidget {
  const _Baris({
    required this.komponen,
    required this.onUbah,
    required this.onHapus,
  });

  final PcComponent komponen;
  final VoidCallback onUbah;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: Row(
        children: [
          const SizedBox(width: RgSpace.s4),
          GambarKomponen(
            komponen: komponen,
            ukuran: RgSize.photoPlateSmall,
            radius: RgRadius.xs,
            padding: 3,
          ),
          const SizedBox(width: RgSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  komponen.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RgType.body.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  '${komponen.type.label} · '
                  '${komponen.specRingkas.take(2).join(' · ')} · '
                  '${Fmt.rupiahRingkas(komponen.harga)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RgType.caption,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Ubah ${komponen.nama}',
            icon: const Icon(Icons.edit_outlined, size: RgSize.iconMd),
            onPressed: onUbah,
          ),
          IconButton(
            tooltip: 'Hapus ${komponen.nama}',
            icon: const Icon(Icons.delete_outline,
                size: RgSize.iconMd, color: RgColors.danger),
            onPressed: onHapus,
          ),
          const SizedBox(width: 4),
        ],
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
