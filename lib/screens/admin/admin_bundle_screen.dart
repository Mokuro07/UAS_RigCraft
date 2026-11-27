import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/component_repository.dart';
import '../../models/bundle.dart';
import '../../models/pc_component.dart';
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
              MaterialPageRoute(builder: (_) => const AdminFormBundleScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: bundles.isEmpty
          ? KeadaanKosong(
              ikon: Icons.layers_outlined,
              judul: 'Belum ada bundle',
              pesan: 'Bundle adalah rakitan siap pakai yang tampil ke pengguna.',
              aksi: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AdminFormBundleScreen(),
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
                        icon: const Icon(Icons.edit_outlined, size: RgSize.iconMd),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AdminFormBundleScreen(awal: b),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus bundle ${b.nama}',
                        icon: const Icon(Icons.delete_outline,
                            size: RgSize.iconMd, color: RgColors.danger),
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('«${b.nama}» dihapus.')),
      );
    }
  }
}

/// Formulir tambah dan ubah bundle.
class AdminFormBundleScreen extends StatefulWidget {
  const AdminFormBundleScreen({super.key, this.awal});
  final Bundle? awal;

  @override
  State<AdminFormBundleScreen> createState() => _AdminFormBundleScreenState();
}

class _AdminFormBundleScreenState extends State<AdminFormBundleScreen> {
  late final TextEditingController _nama;
  late final TextEditingController _kategori;
  late final TextEditingController _deskripsi;
  late final Map<ComponentType, String?> _slot;

  bool get _ubah => widget.awal != null;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    _nama = TextEditingController(text: a?.nama ?? '');
    _kategori = TextEditingController(text: a?.kategori ?? 'Umum');
    _deskripsi = TextEditingController(text: a?.deskripsi ?? '');
    _slot = {for (final t in ComponentType.values) t: null};
    if (a != null) {
      final repo = context.read<ComponentRepository>();
      for (final id in a.komponenIds) {
        final k = repo.byId(id);
        if (k != null) _slot[k.type] = k.id;
      }
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _kategori.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  int get _terisi => _slot.values.where((e) => e != null).length;

  Future<void> _simpan() async {
    if (_nama.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama bundle wajib diisi.')),
      );
      return;
    }
    if (_terisi < ComponentType.values.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${ComponentType.values.length - _terisi} slot belum diisi.',
          ),
        ),
      );
      return;
    }
    final repo = context.read<ComponentRepository>();
    final bundle = Bundle(
      id: _ubah ? widget.awal!.id : repo.idBundleBaru(),
      nama: _nama.text.trim(),
      kategori: _kategori.text.trim().isEmpty ? 'Umum' : _kategori.text.trim(),
      deskripsi: _deskripsi.text.trim(),
      komponenIds: [
        for (final t in ComponentType.values)
          if (_slot[t] != null) _slot[t]!,
      ],
    );
    if (_ubah) {
      await repo.ubahBundle(bundle);
    } else {
      await repo.tambahBundle(bundle);
    }
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bundle «${bundle.nama}» disimpan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<ComponentRepository>();
    final kurang = ComponentType.values.length - _terisi;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(_ubah ? 'Ubah bundle' : 'Tambah bundle'),
        actions: [
          TextButton(onPressed: _simpan, child: const Text('Simpan')),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(RgSpace.s4),
        children: [
          Text('Nama bundle', style: RgType.label),
          const SizedBox(height: 6),
          TextField(
            controller: _nama,
            style: RgType.body,
            decoration: const InputDecoration(hintText: 'Contoh: Rakitan Gaming 1080p'),
          ),
          const SizedBox(height: RgSpace.s4),
          Text('Kategori', style: RgType.label),
          const SizedBox(height: 6),
          TextField(
            controller: _kategori,
            style: RgType.body,
            decoration: const InputDecoration(
              hintText: 'Gaming 1080p / Kerja & Kuliah',
              helperText: 'Kategori dipakai sebagai penyaring di layar pengguna.',
            ),
          ),
          const SizedBox(height: RgSpace.s4),
          Text('Deskripsi', style: RgType.label),
          const SizedBox(height: 6),
          TextField(
            controller: _deskripsi,
            style: RgType.body,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Untuk siapa dan untuk apa rakitan ini.',
            ),
          ),
          const SizedBox(height: RgSpace.s5),
          const Divider(height: 1),
          const SizedBox(height: RgSpace.s4),
          Text('KOMPONEN', style: RgType.overline),
          const SizedBox(height: RgSpace.s2),
          for (final t in ComponentType.values)
            _BarisSlot(
              tipe: t,
              komponen: _slot[t] == null ? null : repo.byId(_slot[t]!),
              onPilih: () => _pilihKomponen(t, repo),
              onKosongkan: () => setState(() => _slot[t] = null),
            ),
          const SizedBox(height: RgSpace.s4),
          if (kurang > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: RgSpace.s2),
              child: Text(
                '$kurang slot belum diisi.',
                style: RgType.caption.copyWith(color: RgColors.warning),
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: kurang == 0 ? _simpan : null,
              child: const Text('Simpan bundle'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pilihKomponen(ComponentType t, ComponentRepository repo) async {
    final pilihan = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      barrierColor: RgColors.scrim,
      builder: (ctx) => _SheetPilihKomponen(tipe: t, repo: repo),
    );
    if (pilihan != null) setState(() => _slot[t] = pilihan);
  }
}

class _BarisSlot extends StatelessWidget {
  const _BarisSlot({
    required this.tipe,
    required this.komponen,
    required this.onPilih,
    required this.onKosongkan,
  });

  final ComponentType tipe;
  final PcComponent? komponen;
  final VoidCallback onPilih;
  final VoidCallback onKosongkan;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: RgColors.border)),
      ),
      child: Row(
        children: [
          Icon(ikonTipe(tipe), size: RgSize.iconMd, color: RgColors.textSecondary),
          const SizedBox(width: RgSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(tipe.label, style: RgType.caption),
                Text(
                  komponen?.nama ?? 'Belum dipilih',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RgType.label.copyWith(
                    fontSize: 13,
                    color: komponen == null ? RgColors.textDisabled : null,
                  ),
                ),
              ],
            ),
          ),
          if (komponen == null)
            TextButton(onPressed: onPilih, child: const Text('Pilih'))
          else ...[
            IconButton(
              tooltip: 'Ganti ${tipe.label}',
              icon: const Icon(Icons.swap_horiz, size: RgSize.iconMd),
              onPressed: onPilih,
            ),
            IconButton(
              tooltip: 'Kosongkan ${tipe.label}',
              icon: const Icon(Icons.close, size: RgSize.iconMd),
              onPressed: onKosongkan,
            ),
          ],
        ],
      ),
    );
  }
}

class _SheetPilihKomponen extends StatefulWidget {
  const _SheetPilihKomponen({required this.tipe, required this.repo});
  final ComponentType tipe;
  final ComponentRepository repo;

  @override
  State<_SheetPilihKomponen> createState() => _SheetPilihKomponenState();
}

class _SheetPilihKomponenState extends State<_SheetPilihKomponen> {
  String _kueri = '';

  @override
  Widget build(BuildContext context) {
    final tinggi = MediaQuery.of(context).size.height;
    final hasil = widget.repo.cari(_kueri, tipe: widget.tipe);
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
            Padding(
              padding: const EdgeInsets.all(RgSpace.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pilih ${widget.tipe.label}', style: RgType.title),
                  const SizedBox(height: RgSpace.s3),
                  TextField(
                    onChanged: (v) => setState(() => _kueri = v),
                    style: RgType.body,
                    decoration: const InputDecoration(
                      isDense: true,
                      hintText: 'Cari komponen',
                      prefixIcon: Icon(Icons.search, size: RgSize.iconMd),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: hasil.isEmpty
                  ? const KeadaanKosong(
                      ikon: Icons.search_off,
                      judul: 'Tidak ada hasil',
                      pesan: 'Coba kata kunci lain.',
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: hasil.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (ctx, i) {
                        final k = hasil[i];
                        return ListTile(
                          title: Text(k.nama, style: RgType.label),
                          subtitle: Text(
                            k.specRingkas.join(' · '),
                            style: RgType.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            Fmt.rupiahRingkas(k.harga),
                            style: RgType.numeric.copyWith(fontSize: 13),
                          ),
                          onTap: () => Navigator.of(ctx).pop(k.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
