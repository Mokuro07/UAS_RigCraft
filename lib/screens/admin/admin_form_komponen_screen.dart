import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/component_repository.dart';
import '../../data/field_spec.dart';
import '../../models/pc_component.dart';
import '../../theme/design_tokens.dart';

/// Formulir tambah dan ubah komponen (spesifikasi §8.7).
///
/// Kolom yang ditampilkan dibangun dari [fieldPerTipe], jadi menambah kolom
/// teknis baru cukup diubah di satu berkas.
class AdminFormKomponenScreen extends StatefulWidget {
  const AdminFormKomponenScreen({super.key, this.awal, this.tipeAwal});

  /// Null berarti mode tambah.
  final PcComponent? awal;
  final ComponentType? tipeAwal;

  @override
  State<AdminFormKomponenScreen> createState() => _AdminFormKomponenScreenState();
}

class _AdminFormKomponenScreenState extends State<AdminFormKomponenScreen> {
  final _formKey = GlobalKey<FormState>();
  late ComponentType _tipe;
  final Map<String, TextEditingController> _ctrl = {};
  Map<String, String> _galat = {};
  bool _kotor = false;

  bool get _ubah => widget.awal != null;

  @override
  void initState() {
    super.initState();
    _tipe = widget.awal?.type ?? widget.tipeAwal ?? ComponentType.cpu;
    _muatNilai();
  }

  void _muatNilai() {
    _ctrl.clear();
    for (final f in [...fieldUmum, ...fieldPerTipe[_tipe]!]) {
      final nilai = widget.awal == null ? null : f.baca(widget.awal!);
      _ctrl[f.kunci] = TextEditingController(text: nilai?.toString() ?? '');
    }
  }

  @override
  void dispose() {
    for (final c in _ctrl.values) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, String> get _nilai => {
        for (final e in _ctrl.entries) e.key: e.value.text,
      };

  Future<void> _gantiTipe(ComponentType t) async {
    if (t == _tipe) return;
    if (_kotor) {
      final ya = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Ganti jenis komponen?'),
          content: const Text(
            'Isian teknis yang sudah diketik akan dikosongkan karena kolomnya '
            'berbeda per jenis.',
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
    setState(() {
      _tipe = t;
      _galat = {};
      _muatNilai();
      _kotor = false;
    });
  }

  Future<void> _simpan() async {
    final galat = validasiIsian(_tipe, _nilai);
    if (galat.isNotEmpty) {
      setState(() => _galat = galat);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${galat.length} kolom belum benar.')),
      );
      return;
    }
    setState(() => _galat = {});

    final repo = context.read<ComponentRepository>();
    final id = _ubah ? widget.awal!.id : repo.idBaru(_tipe);
    final komponen = bangunKomponen(
      tipe: _tipe,
      id: id,
      nilai: _nilai,
      imageAsset: widget.awal?.imageAsset,
    );

    if (_ubah) {
      await repo.ubahKomponen(komponen);
    } else {
      final ok = await repo.tambahKomponen(komponen);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ID komponen sudah dipakai.')),
        );
        return;
      }
    }

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _ubah ? '«${komponen.nama}» diperbarui.' : '«${komponen.nama}» ditambahkan.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_kotor,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ya = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Buang perubahan?'),
            content: const Text('Isian yang belum disimpan akan hilang.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Lanjut mengisi'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Buang',
                    style: TextStyle(color: RgColors.danger)),
              ),
            ],
          ),
        );
        if (ya == true && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Kembali',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          title: Text(_ubah ? 'Ubah komponen' : 'Tambah komponen'),
          actions: [
            TextButton(onPressed: _simpan, child: const Text('Simpan')),
            const SizedBox(width: 4),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(RgSpace.s4),
            children: [
              Text('JENIS KOMPONEN', style: RgType.overline),
              const SizedBox(height: RgSpace.s2),
              Wrap(
                spacing: RgSpace.s2,
                runSpacing: RgSpace.s2,
                children: [
                  for (final t in ComponentType.values)
                    _Chip(
                      label: t.label,
                      aktif: t == _tipe,
                      onTap: _ubah ? null : () => _gantiTipe(t),
                    ),
                ],
              ),
              if (_ubah) ...[
                const SizedBox(height: RgSpace.s2),
                Text(
                  'Jenis komponen tidak dapat diubah saat menyunting.',
                  style: RgType.caption,
                ),
              ],
              const SizedBox(height: RgSpace.s5),
              const Divider(height: 1),
              const SizedBox(height: RgSpace.s4),
              Text('UMUM', style: RgType.overline),
              const SizedBox(height: RgSpace.s3),
              for (final f in fieldUmum) _Field(f: f, ctrl: _ctrl, galat: _galat,
                  onUbah: () => setState(() => _kotor = true)),
              const SizedBox(height: RgSpace.s5),
              const Divider(height: 1),
              const SizedBox(height: RgSpace.s4),
              Text('TEKNIS', style: RgType.overline),
              const SizedBox(height: RgSpace.s3),
              for (final f in fieldPerTipe[_tipe]!)
                _Field(f: f, ctrl: _ctrl, galat: _galat,
                    onUbah: () => setState(() => _kotor = true)),
              const SizedBox(height: RgSpace.s5),
              Text(
                'Field bertanda * wajib diisi. Komponen tanpa kolom teknis '
                'lengkap akan dianggap tidak dapat dipasang saat diperiksa.',
                style: RgType.caption,
              ),
              const SizedBox(height: RgSpace.s4),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _simpan,
                  child: Text(_ubah ? 'Simpan perubahan' : 'Tambah komponen'),
                ),
              ),
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.f,
    required this.ctrl,
    required this.galat,
    required this.onUbah,
  });

  final FieldSpec f;
  final Map<String, TextEditingController> ctrl;
  final Map<String, String> galat;
  final VoidCallback onUbah;

  @override
  Widget build(BuildContext context) {
    final c = ctrl[f.kunci]!;
    final pesan = galat[f.kunci];

    Widget isian;
    if (f.jenis == JenisField.pilihan) {
      isian = DropdownButtonFormField<String>(
        initialValue: f.pilihan.contains(c.text) ? c.text : null,
        isExpanded: true,
        style: RgType.body,
        dropdownColor: RgColors.surfaceRaised,
        decoration: InputDecoration(
          hintText: 'Pilih ${f.label.toLowerCase()}',
          errorText: pesan,
        ),
        items: [
          for (final p in f.pilihan)
            DropdownMenuItem(value: p, child: Text(p, style: RgType.body)),
        ],
        onChanged: (v) {
          c.text = v ?? '';
          onUbah();
        },
      );
    } else {
      isian = TextFormField(
        controller: c,
        onChanged: (_) => onUbah(),
        keyboardType:
            f.jenis == JenisField.angka ? TextInputType.number : TextInputType.text,
        inputFormatters: f.jenis == JenisField.angka
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        style: f.jenis == JenisField.angka ? RgType.numeric : RgType.body,
        decoration: InputDecoration(
          hintText: f.jenis == JenisField.angka ? '0' : 'Contoh isian',
          // prefixText hanya muncul saat fokus/terisi; prefixIcon selalu tampil
          // sehingga mata uang Rupiah terlihat sebelum admin mulai mengetik.
          prefixIcon: f.satuan == 'Rp'
              ? const Padding(
                  padding: EdgeInsets.only(left: 12, right: 6),
                  child: Text('Rp', style: RgType.numeric),
                )
              : null,
          prefixIconConstraints:
              const BoxConstraints(minWidth: 0, minHeight: 0),
          suffixText: (f.satuan != null && f.satuan != 'Rp') ? f.satuan : null,
          errorText: pesan,
          helperText: f.bantuan,
          helperMaxLines: 2,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: RgSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(f.label, style: RgType.label),
              if (f.wajib)
                Text(' *', style: RgType.label.copyWith(color: RgColors.danger)),
            ],
          ),
          const SizedBox(height: 6),
          isian,
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.aktif, this.onTap});
  final String label;
  final bool aktif;
  final VoidCallback? onTap;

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
