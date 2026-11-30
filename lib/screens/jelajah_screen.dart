import 'package:flutter/material.dart';

import '../models/pc_component.dart';
import '../theme/design_tokens.dart';
import '../widgets/daftar_komponen.dart';
import '../widgets/visual.dart';

/// Layar jelajah katalog dari ikon pencarian di beranda.
///
/// Menampilkan kategori, spesifikasi, dan harga saja. Status kecocokan sengaja
/// tidak ditampilkan karena di sini pengguna belum menyusun rakitan.
class JelajahScreen extends StatefulWidget {
  const JelajahScreen({super.key, this.tipeAwal});

  final ComponentType? tipeAwal;

  @override
  State<JelajahScreen> createState() => _JelajahScreenState();
}

class _JelajahScreenState extends State<JelajahScreen> {
  late ComponentType _tipe;

  @override
  void initState() {
    super.initState();
    _tipe = widget.tipeAwal ?? ComponentType.cpu;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Jelajah komponen'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: RgSpace.s4,
                vertical: RgSpace.s2,
              ),
              itemCount: ComponentType.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: RgSpace.s2),
              itemBuilder: (ctx, i) {
                final t = ComponentType.values[i];
                return ChipSaring(
                  label: t.label,
                  ikon: ikonTipe(t),
                  aktif: t == _tipe,
                  aktifTerang: true,
                  onTap: () => setState(() => _tipe = t),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: DaftarKomponen(
              key: ValueKey(_tipe),
              tipe: _tipe,
              modeJelajah: true,
            ),
          ),
        ],
      ),
    );
  }
}
