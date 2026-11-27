import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/build_config.dart';
import '../models/bundle.dart';
import '../models/pc_component.dart';
import 'seed_data.dart';

/// Repositori katalog komponen dan bundle (lapisan data).
///
/// Sumber awal adalah `assets/data/catalog.json` yang dihasilkan dari dataset
/// Kaggle. Perubahan admin disimpan sebagai tambalan pada penyimpanan lokal,
/// sehingga berkas aset tetap utuh dan katalog bisa dikembalikan ke kondisi
/// awal lewat [aturUlang].
class ComponentRepository extends ChangeNotifier {
  ComponentRepository({
    List<PcComponent>? awal,
    List<Bundle>? bundleAwal,
    this.pakaiPenyimpanan = true,
  })  : _all = List<PcComponent>.of(awal ?? seedKomponen),
        _bundle = List<Bundle>.of(bundleAwal ?? const <Bundle>[]);

  static const String _kunciKomponen = 'rigcraft.katalog.komponen';
  static const String _kunciBundle = 'rigcraft.katalog.bundle';

  final bool pakaiPenyimpanan;

  List<PcComponent> _all;
  List<Bundle> _bundle;
  final List<SavedBuild> _tersimpan = [];
  Map<String, dynamic> _meta = const {};
  bool _siap = false;

  bool get siap => _siap;
  Map<String, dynamic> get meta => Map.unmodifiable(_meta);

  List<PcComponent> get semua => List.unmodifiable(_all);

  List<Bundle> get bundles => List.unmodifiable(_bundle);

  List<PcComponent> byType(ComponentType t) =>
      _all.where((c) => c.type == t).toList();

  PcComponent? byId(String id) {
    for (final c in _all) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<PcComponent> cari(String kueri, {ComponentType? tipe}) {
    final q = kueri.trim().toLowerCase();
    return _all.where((c) {
      if (tipe != null && c.type != tipe) return false;
      if (q.isEmpty) return true;
      return c.teksCari.contains(q);
    }).toList();
  }

  /// Jumlah komponen per jenis, untuk kartu statistik admin.
  Map<ComponentType, int> get jumlahPerTipe => {
        for (final t in ComponentType.values)
          t: _all.where((c) => c.type == t).length,
      };

  /// Memuat katalog dari aset, lalu menimpa dengan tambalan admin bila ada.
  Future<void> muat() async {
    try {
      final mentah = await rootBundle.loadString('assets/data/catalog.json');
      final data = jsonDecode(mentah) as Map<String, dynamic>;
      _meta = (data['meta'] as Map?)?.cast<String, dynamic>() ?? const {};
      final daftar = (data['komponen'] as List? ?? const [])
          .map((e) => PcComponent.fromJson(e as Map<String, dynamic>))
          .toList();
      if (daftar.isNotEmpty) _all = daftar;
      final bundleAset = (data['bundle'] as List? ?? const [])
          .map((e) => Bundle.fromJson(e as Map<String, dynamic>))
          .toList();
      if (bundleAset.isNotEmpty) _bundle = bundleAset;
    } catch (e) {
      debugPrint('Katalog aset gagal dimuat, memakai data cadangan: $e');
    }

    if (pakaiPenyimpanan) {
      try {
        final sp = await SharedPreferences.getInstance();
        final komponenTersimpan = sp.getString(_kunciKomponen);
        if (komponenTersimpan != null) {
          final daftar = (jsonDecode(komponenTersimpan) as List)
              .map((e) => PcComponent.fromJson(e as Map<String, dynamic>))
              .toList();
          if (daftar.isNotEmpty) _all = daftar;
        }
        final bundleTersimpan = sp.getString(_kunciBundle);
        if (bundleTersimpan != null) {
          _bundle = (jsonDecode(bundleTersimpan) as List)
              .map((e) => Bundle.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (e) {
        debugPrint('Tambalan admin gagal dimuat: $e');
      }
    }

    _siap = true;
    notifyListeners();
  }

  Future<void> _simpan() async {
    if (!pakaiPenyimpanan) return;
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setString(
        _kunciKomponen,
        jsonEncode(_all.map((e) => e.toJson()).toList()),
      );
      await sp.setString(
        _kunciBundle,
        jsonEncode(_bundle.map((e) => e.toJson()).toList()),
      );
    } catch (e) {
      debugPrint('Tambalan admin gagal disimpan: $e');
    }
  }

  // ------------------------------------------------------------- komponen CRUD

  /// Menambah komponen baru. Mengembalikan false bila id sudah dipakai.
  Future<bool> tambahKomponen(PcComponent komponen) async {
    if (byId(komponen.id) != null) return false;
    _all = [..._all, komponen];
    notifyListeners();
    await _simpan();
    return true;
  }

  Future<void> ubahKomponen(PcComponent komponen) async {
    _all = _all.map((c) => c.id == komponen.id ? komponen : c).toList();
    notifyListeners();
    await _simpan();
  }

  Future<void> hapusKomponen(String id) async {
    _all = _all.where((c) => c.id != id).toList();
    // Bundle yang memuat komponen terhapus dibiarkan; layar admin menandainya
    // sebagai "komponen hilang" supaya admin memutuskan sendiri.
    notifyListeners();
    await _simpan();
  }

  /// Membuat id baru yang belum dipakai, contoh: `cpu-baru-3`.
  String idBaru(ComponentType t) {
    var i = 1;
    while (byId('${t.name}-baru-$i') != null) {
      i++;
    }
    return '${t.name}-baru-$i';
  }

  // --------------------------------------------------------------- bundle CRUD

  Bundle? bundleById(String id) {
    for (final b in _bundle) {
      if (b.id == id) return b;
    }
    return null;
  }

  Future<bool> tambahBundle(Bundle bundle) async {
    if (bundleById(bundle.id) != null) return false;
    _bundle = [..._bundle, bundle];
    notifyListeners();
    await _simpan();
    return true;
  }

  Future<void> ubahBundle(Bundle bundle) async {
    _bundle = _bundle.map((b) => b.id == bundle.id ? bundle : b).toList();
    notifyListeners();
    await _simpan();
  }

  Future<void> hapusBundle(String id) async {
    _bundle = _bundle.where((b) => b.id != id).toList();
    notifyListeners();
    await _simpan();
  }

  String idBundleBaru() {
    var i = 1;
    while (bundleById('bundle-$i') != null) {
      i++;
    }
    return 'bundle-$i';
  }

  /// Mengembalikan katalog dan bundle ke kondisi berkas aset.
  Future<void> aturUlang() async {
    if (pakaiPenyimpanan) {
      final sp = await SharedPreferences.getInstance();
      await sp.remove(_kunciKomponen);
      await sp.remove(_kunciBundle);
    }
    _all = List<PcComponent>.of(seedKomponen);
    _bundle = [];
    _siap = false;
    notifyListeners();
    await muat();
  }

  // ------------------------------------------------------------ rakitan simpan

  List<SavedBuild> get riwayat =>
      List.unmodifiable(_tersimpan.reversed.toList());

  /// Menyimpan rakitan beserta nilai turunan hasil hitung saat penyimpanan,
  /// meniru kolom total_harga, total_daya_watt, dan rekomendasi_psu_watt pada
  /// tabel rakitan (sub-bab 3.4.5 dokumen perancangan).
  void simpan(SavedBuild build) {
    _tersimpan.add(build);
    notifyListeners();
  }

  void hapus(String nama) {
    _tersimpan.removeWhere((b) => b.nama == nama);
    notifyListeners();
  }
}
