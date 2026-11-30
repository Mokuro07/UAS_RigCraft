import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/component_repository.dart';
import '../../models/build_config.dart';
import '../../models/bundle.dart';
import '../../models/pc_component.dart';
import '../../providers/configurator_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/daftar_komponen.dart';
import '../../widgets/panel_daya.dart';

/// Penyusun bundle versi admin.
///
/// Alurnya sengaja dibuat sama dengan perakitan milik pengguna: satu langkah
/// per jenis komponen, ketukan hanya menandai pilihan, dan perpindahan langkah
/// menunggu tombol Lanjut. Bedanya, setelah langkah PSU admin dibawa ke halaman
/// identitas bundle, bukan langsung menyimpan.
class AdminBundleBuilderScreen extends StatefulWidget {
  const AdminBundleBuilderScreen({super.key, this.awal});

  /// Null berarti bundle baru.
  final Bundle? awal;

  @override
  State<AdminBundleBuilderScreen> createState() =>
      _AdminBundleBuilderScreenState();
}

class _AdminBundleBuilderScreenState extends State<AdminBundleBuilderScreen> {
  late final ComponentRepository _repo;
  late final ConfiguratorProvider _prov;
  int _langkah = 0;

  List<ComponentType> get _urutan => BuildConfig.stepCasingFirst;
  ComponentType get _tipe => _urutan[_langkah];
  bool get _terakhir => _langkah == _urutan.length - 1;

  @override
  void initState() {
    super.initState();
    _repo = context.read<ComponentRepository>();
    // simpanOtomatis: false — draf bundle tidak boleh menimpa rakitan pribadi
    // pengguna yang tersimpan di perangkat yang sama.
    _prov = ConfiguratorProvider(repository: _repo, simpanOtomatis: false);
    final a = widget.awal;
    if (a != null) {
      for (final id in a.komponenIds) {
        final k = _repo.byId(id);
        if (k != null) _prov.pilih(k);
      }
    }
  }

  @override
  void dispose() {
    _prov.dispose();
    super.dispose();
  }

  void _ke(int i) => setState(() => _langkah = i.clamp(0, _urutan.length - 1));

  void _lanjut() {
    if (!_terakhir) {
      _ke(_langkah + 1);
      return;
    }
    final terpilih = _prov.config.semuaKomponen.map((e) => e.id).toList();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminBundleIdentitasScreen(
          komponenIds: terpilih,
          awal: widget.awal,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ConfiguratorProvider>.value(
      value: _prov,
      child: Builder(
        builder: (ctx) {
          final prov = ctx.watch<ConfiguratorProvider>();
          final terisi = prov.config.jumlahTerpilih;
          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: 'Kembali',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(ctx).maybePop(),
              ),
              title: Text(widget.awal == null ? 'Bundle baru' : 'Ubah bundle'),
            ),
            body: Column(
              children: [
                _Kepala(
                  langkah: _langkah,
                  total: _urutan.length,
                  tipe: _tipe,
                  terisi: terisi,
                ),
                const Divider(height: 1),
                Expanded(
                  child: Column(
                    children: [
                      if (_tipe == ComponentType.psu) PanelDaya(prov: prov),
                      Expanded(
                        child: DaftarKomponen(
                          key: ValueKey(_tipe),
                          tipe: _tipe,
                          paddingBawah: RgSpace.s4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: _BilahBawah(
              terakhir: _terakhir,
              bisaMundur: _langkah > 0,
              onLewati: () => _ke(_langkah + 1),
              onMundur: () => _ke(_langkah - 1),
              onLanjut: _lanjut,
            ),
          );
        },
      ),
    );
  }
}

class _Kepala extends StatelessWidget {
  const _Kepala({
    required this.langkah,
    required this.total,
    required this.tipe,
    required this.terisi,
  });

  final int langkah;
  final int total;
  final ComponentType tipe;
  final int terisi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RgSpace.s4,
        RgSpace.s3,
        RgSpace.s4,
        RgSpace.s3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Pilih ${tipe.label}', style: RgType.title)),
              Text('$terisi dari $total', style: RgType.caption),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(RgRadius.pill),
            child: LinearProgressIndicator(
              value: (langkah + 1) / total,
              minHeight: 3,
              backgroundColor: RgColors.border,
              valueColor: AlwaysStoppedAnimation(RgColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _BilahBawah extends StatelessWidget {
  const _BilahBawah({
    required this.terakhir,
    required this.bisaMundur,
    required this.onLewati,
    required this.onMundur,
    required this.onLanjut,
  });

  final bool terakhir;
  final bool bisaMundur;
  final VoidCallback onLewati;
  final VoidCallback onMundur;
  final VoidCallback onLanjut;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.all(RgSpace.s3),
        decoration: BoxDecoration(
          color: RgColors.surface,
          border: Border(top: BorderSide(color: RgColors.border)),
        ),
        // Sama seperti bilah pada alur pengguna: tiga tombol satu baris, tanpa
        // teks yang terlipat.
        child: Row(
          children: [
            SizedBox(
              width: 84,
              child: OutlinedButton(
                onPressed: terakhir ? null : onLewati,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: RgColors.textSecondary,
                ),
                child: const Text('Lewati', maxLines: 1, softWrap: false),
              ),
            ),
            const SizedBox(width: RgSpace.s2),
            SizedBox(
              width: 92,
              child: OutlinedButton(
                onPressed: bisaMundur ? onMundur : null,
                style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                child: const Text('Kembali', maxLines: 1, softWrap: false),
              ),
            ),
            const SizedBox(width: RgSpace.s2),
            Expanded(
              child: FilledButton(
                onPressed: onLanjut,
                child: Text(
                  terakhir ? 'Ringkasan' : 'Lanjut',
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Halaman identitas bundle: diisi setelah seluruh komponen lengkap.
class AdminBundleIdentitasScreen extends StatefulWidget {
  const AdminBundleIdentitasScreen({
    super.key,
    required this.komponenIds,
    this.awal,
  });

  final List<String> komponenIds;
  final Bundle? awal;

  @override
  State<AdminBundleIdentitasScreen> createState() =>
      _AdminBundleIdentitasScreenState();
}

class _AdminBundleIdentitasScreenState
    extends State<AdminBundleIdentitasScreen> {
  late final TextEditingController _nama;
  late final TextEditingController _kategori;
  late final TextEditingController _deskripsi;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    _nama = TextEditingController(text: a?.nama ?? '');
    _kategori = TextEditingController(text: a?.kategori ?? 'Umum');
    _deskripsi = TextEditingController(text: a?.deskripsi ?? '');
  }

  @override
  void dispose() {
    _nama.dispose();
    _kategori.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_nama.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nama bundle wajib diisi.')));
      return;
    }
    final repo = context.read<ComponentRepository>();
    final bundle = Bundle(
      id: widget.awal?.id ?? repo.idBundleBaru(),
      nama: _nama.text.trim(),
      kategori: _kategori.text.trim().isEmpty ? 'Umum' : _kategori.text.trim(),
      deskripsi: _deskripsi.text.trim(),
      komponenIds: widget.komponenIds,
    );
    if (widget.awal == null) {
      await repo.tambahBundle(bundle);
    } else {
      await repo.ubahBundle(bundle);
    }
    if (!mounted) return;
    // Kembali ke daftar bundle, melewati halaman penyusun.
    Navigator.of(context).pop();
    Navigator.of(context).pop();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('«${bundle.nama}» tersimpan.')));
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<ComponentRepository>();
    final isi = widget.komponenIds
        .map(repo.byId)
        .whereType<PcComponent>()
        .toList();
    final total = isi.fold<int>(0, (j, k) => j + k.harga);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Identitas bundle'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(RgSpace.s4),
        children: [
          Text('RINGKASAN', style: RgType.overline),
          const SizedBox(height: RgSpace.s2),
          Text(
            '${isi.length} komponen · ${Fmt.rupiah(total)}',
            style: RgType.numeric,
          ),
          const SizedBox(height: RgSpace.s4),
          for (final k in isi)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(child: Text(k.type.label, style: RgType.caption)),
                  Flexible(
                    child: Text(
                      k.nama,
                      style: RgType.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: RgSpace.s5),
          const Divider(height: 1),
          const SizedBox(height: RgSpace.s4),
          Text('IDENTITAS BUNDLE', style: RgType.overline),
          const SizedBox(height: RgSpace.s3),
          Text('Nama bundle', style: RgType.label),
          const SizedBox(height: 6),
          TextField(
            controller: _nama,
            style: RgType.body,
            decoration: const InputDecoration(
              hintText: 'Contoh: Rakitan Gaming 1080p',
            ),
          ),
          const SizedBox(height: RgSpace.s4),
          Text('Kategori', style: RgType.label),
          const SizedBox(height: 6),
          TextField(
            controller: _kategori,
            style: RgType.body,
            decoration: const InputDecoration(
              hintText: 'Gaming 1080p / Kerja & Kuliah',
              helperText:
                  'Kategori dipakai sebagai penyaring di layar pengguna.',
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
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _simpan,
              child: const Text('Simpan bundle'),
            ),
          ),
        ],
      ),
    );
  }
}
