import 'package:flutter/material.dart';

import '../models/pc_component.dart';
import '../widgets/daftar_komponen.dart';

/// Daftar komponen satu kategori, dibuka dari beranda.
class KatalogScreen extends StatelessWidget {
  const KatalogScreen({super.key, required this.tipe});

  final ComponentType tipe;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(tipe.label),
      ),
      body: DaftarKomponen(tipe: tipe),
    );
  }
}
