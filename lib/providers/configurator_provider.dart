import 'package:flutter/foundation.dart';

import '../data/component_repository.dart';
import '../models/build_config.dart';
import '../models/constraint_result.dart';
import '../models/pc_component.dart';
import '../services/constraint_engine.dart';
import '../services/price_calculator.dart';
import '../services/thermal_analyzer.dart';

/// Pilihan urutan pada bilah saring daftar komponen.
enum UrutanKomponen {
  semua('Semua'),
  hargaTerendah('Harga terendah'),
  hargaTertinggi('Harga tertinggi'),
  bestSeller('Best seller'),
  cocok('Cocok'),
  pertimbangan('Pertimbangan');

  const UrutanKomponen(this.label);
  final String label;
}

/// ConfiguratorState: satu sumber kebenaran untuk seluruh pilihan rakitan.
/// Setiap perubahan memicu validasi ulang Constraint Engine dan
/// pemberitahuan kepada widget pendengar (notifyListeners).
class ConfiguratorProvider extends ChangeNotifier {
  ConfiguratorProvider({
    ComponentRepository? repository,
    this.engine = const ConstraintEngine(),
    this.harga = const PriceCalculator(),
    this.termal = const ThermalAnalyzer(),
  }) : repo = repository ?? ComponentRepository() {
    // Katalog dapat berubah dari layar admin; penyusun rakitan harus ikut
    // membangun ulang daftar kandidatnya.
    repo.addListener(notifyListeners);
  }

  @override
  void dispose() {
    repo.removeListener(notifyListeners);
    super.dispose();
  }

  final ComponentRepository repo;
  final ConstraintEngine engine;
  final PriceCalculator harga;
  final ThermalAnalyzer termal;

  BuildConfig _config = const BuildConfig();
  BuildConfig get config => _config;

  int _langkah = 0;
  int get langkah => _langkah;

  String? _notifikasi;
  String? get notifikasi => _notifikasi;

  // ------------------------------------------------------------ turunan
  List<ComponentType> get langkahAktif => _config.langkah;
  ComponentType get tipeSaatIni => langkahAktif[_langkah.clamp(0, langkahAktif.length - 1)];

  int get totalHarga => harga.totalHarga(_config);
  int get totalDaya => engine.dayaTotal(cpu: _config.cpu, gpu: _config.gpu);
  int get rekomendasiPsu => engine.rekomendasiPsu(totalDaya);
  bool get melebihiAnggaran => harga.melebihiAnggaran(_config);
  String get statusTermal => termal.statusTermal(_config);

  List<PcComponent> kandidat(ComponentType t) => repo.byType(t);

  // ------------------------------------------------------ saringan dan urutan

  UrutanKomponen _urutan = UrutanKomponen.semua;
  UrutanKomponen get urutan => _urutan;

  String? _merek;
  String? get merekAktif => _merek;

  void aturUrutan(UrutanKomponen u) {
    if (_urutan == u) return;
    _urutan = u;
    notifyListeners();
  }

  void aturMerek(String? m) {
    if (_merek == m) return;
    _merek = m;
    notifyListeners();
  }

  /// Merek yang benar-benar ada pada satu jenis komponen.
  List<String> merekTersedia(ComponentType t) {
    final set = <String>{for (final k in repo.byType(t)) k.merek};
    set.removeWhere((e) => e.isEmpty);
    return set.toList()..sort();
  }

  int _jumlahDiBundle(PcComponent k) =>
      repo.bundles.where((b) => b.komponenIds.contains(k.id)).length;

  /// Kandidat setelah disaring merek dan diurutkan.
  ///
  /// "Best seller" di sini berarti paling sering dipakai pada rakitan siap
  /// pakai buatan admin, karena katalog belum punya data penjualan.
  List<PcComponent> kandidatTerfilter(ComponentType t) {
    final list = repo.byType(t).where((k) {
      if (_merek != null && k.merek != _merek) return false;
      return true;
    }).toList();

    int peringkat(PcComponent k) => switch (status(k).status) {
          CompatStatus.kompatibel || CompatStatus.terpilih => 0,
          CompatStatus.peringatan => 1,
          CompatStatus.tidakKompatibel => 2,
        };

    switch (_urutan) {
      case UrutanKomponen.semua:
      case UrutanKomponen.hargaTerendah:
        list.sort((a, b) => a.harga.compareTo(b.harga));
      case UrutanKomponen.hargaTertinggi:
        list.sort((a, b) => b.harga.compareTo(a.harga));
      case UrutanKomponen.bestSeller:
        list.sort((a, b) {
          final d = _jumlahDiBundle(b).compareTo(_jumlahDiBundle(a));
          return d != 0 ? d : a.harga.compareTo(b.harga);
        });
      case UrutanKomponen.cocok:
        list.sort((a, b) {
          final d = peringkat(a).compareTo(peringkat(b));
          return d != 0 ? d : a.harga.compareTo(b.harga);
        });
      case UrutanKomponen.pertimbangan:
        list.sort((a, b) {
          final d = peringkat(b).compareTo(peringkat(a));
          return d != 0 ? d : a.harga.compareTo(b.harga);
        });
    }
    return list;
  }

  /// Catu daya hanya dapat dipilih setelah seluruh komponen lain terpasang.
  ///
  /// Alasannya: kebutuhan daya baru diketahui setelah prosesor dan kartu grafis
  /// dipilih, sehingga daftar catu daya tanpa angka kebutuhan hanya menebak.
  bool get bolehPilihPsu {
    final c = _config;
    return c.casing != null &&
        c.cpu != null &&
        c.motherboard != null &&
        c.gpu != null &&
        c.cooler != null &&
        c.ram.isNotEmpty &&
        c.storage.isNotEmpty;
  }

  ConstraintResult status(PcComponent k) => engine.periksa(k, _config);

  /// Status terburuk dari seluruh komponen yang sudah dipilih.
  CompatStatus get statusKeseluruhan {
    var hasil = CompatStatus.kompatibel;
    for (final k in _config.semuaKomponen) {
      final s = engine.periksa(k, _config).status;
      if (s == CompatStatus.tidakKompatibel) return CompatStatus.tidakKompatibel;
      if (s == CompatStatus.peringatan) hasil = CompatStatus.peringatan;
    }
    return hasil;
  }

  /// Kalimat pendek untuk strip status pada beranda.
  String get catatanRingkas {
    if (_config.semuaKomponen.isEmpty) return 'Belum ada komponen dipilih.';
    final jumlah = _config.semuaKomponen.length;
    final s = statusKeseluruhan;
    return switch (s) {
      CompatStatus.kompatibel => '$jumlah dari $jumlah komponen lolos pemeriksaan',
      CompatStatus.peringatan => '$jumlah komponen, ada catatan daya atau termal',
      CompatStatus.tidakKompatibel => '$jumlah komponen, ada yang tidak dapat dipasang',
      CompatStatus.terpilih => '$jumlah komponen siap',
    };
  }

  /// Kandidat yang boleh dipilih pada langkah saat ini.
  List<PcComponent> get kandidatTersedia =>
      kandidat(tipeSaatIni).where((k) => status(k).bolehDipilih).toList();

  // ------------------------------------------------------------ aksi
  void gantiMode(BuildMode mode) {
    if (_config.mode == mode) return;
    _config = _config.copyWith(mode: mode);
    _langkah = 0;
    _notifikasi = 'Mode diubah ke ${mode.label}. Langkah pemilihan disusun ulang.';
    notifyListeners();
  }

  void aturAnggaran(int budget) {
    _config = _config.copyWith(budget: budget);
    notifyListeners();
  }

  void aturKategori(String kategoriId) {
    _config = _config.copyWith(kategoriId: kategoriId);
    notifyListeners();
  }

  /// Ketuk ulang komponen yang sudah terpasang pada slotnya = lepaskan pilihan.
  bool sudahDipilih(PcComponent komponen) =>
      _config.slot(komponen.type)?.id == komponen.id;

  /// Melepas komponen dari slotnya tanpa menggeser langkah.
  void lepas(ComponentType tipe) {
    _config = switch (tipe) {
      ComponentType.casing => _config.copyWith(hapusCasing: true),
      ComponentType.cpu => _config.copyWith(hapusCpu: true),
      ComponentType.motherboard => _config.copyWith(hapusMotherboard: true),
      ComponentType.gpu => _config.copyWith(hapusGpu: true),
      ComponentType.cooler => _config.copyWith(hapusCooler: true),
      ComponentType.psu => _config.copyWith(hapusPsu: true),
      ComponentType.ram => _config.copyWith(ram: const []),
      ComponentType.storage => _config.copyWith(storage: const []),
    };
    _notifikasi = '${tipe.label} dilepas dari rakitan.';
    notifyListeners();
  }

  /// Ketuk komponen: memilih, atau membatalkan bila komponen itu sudah terpilih.
  /// Langkah TIDAK berpindah sendiri; perpindahan hanya lewat tombol Lanjut.
  void pilih(PcComponent komponen) {
    if (sudahDipilih(komponen)) {
      lepas(komponen.type);
      return;
    }
    final hasil = engine.periksa(komponen, _config);
    if (!hasil.bolehDipilih) {
      _notifikasi = hasil.alasanUtama?.pesan ?? 'Komponen tidak kompatibel.';
      notifyListeners();
      return;
    }
    switch (komponen.type) {
      case ComponentType.casing:
        _config = _config.copyWith(casing: komponen);
      case ComponentType.cpu:
        _config = _config.copyWith(cpu: komponen);
      case ComponentType.motherboard:
        _config = _config.copyWith(motherboard: komponen);
      case ComponentType.gpu:
        _config = _config.copyWith(gpu: komponen);
      case ComponentType.cooler:
        _config = _config.copyWith(cooler: komponen);
      case ComponentType.ram:
        _config = _config.copyWith(ram: [komponen]);
      case ComponentType.storage:
        _config = _config.copyWith(storage: [komponen]);
      case ComponentType.psu:
        _config = _config.copyWith(psu: komponen);
    }
    if (!_jalankanAutoReset()) {
      _notifikasi =
          '${komponen.nama} dipilih. Tekan Lanjut untuk ke langkah berikutnya.';
    }
    notifyListeners();
  }

  /// Indeks langkah pertama yang slotnya masih kosong, atau -1 bila semua terisi.
  int get langkahBelumTerisi {
    for (var i = 0; i < langkahAktif.length; i++) {
      if (_config.slot(langkahAktif[i]) == null) return i;
    }
    return -1;
  }

  /// Aturan 7: validasi ulang komponen hilir setelah komponen hulu berubah.
  /// Mengembalikan true bila ada slot hilir yang direset.
  bool _jalankanAutoReset() {
    final List<({ComponentType slot, String pesan})> reset =
        engine.resolusiKonflik(_config);
    if (reset.isEmpty) return false;
    var kerja = _config;
    for (final r in reset) {
      kerja = switch (r.slot) {
        ComponentType.motherboard => kerja.copyWith(hapusMotherboard: true),
        ComponentType.gpu => kerja.copyWith(hapusGpu: true),
        ComponentType.cooler => kerja.copyWith(hapusCooler: true),
        ComponentType.psu => kerja.copyWith(hapusPsu: true),
        ComponentType.ram => kerja.copyWith(ram: const []),
        _ => kerja,
      };
    }
    _config = kerja;
    _notifikasi = reset.map((e) => e.pesan).join('  |  ');
    return true;
  }

  void keLangkah(int i) {
    final int baru = i.clamp(0, langkahAktif.length - 1);
    if (baru == _langkah) return;
    _langkah = baru;
    notifyListeners();
  }

  void mundur() => keLangkah(_langkah - 1);
  void maju() => keLangkah(_langkah + 1);

  void bersihkan() {
    _config = BuildConfig(mode: _config.mode, kategoriId: _config.kategoriId,
        budget: _config.budget);
    _langkah = 0;
    _notifikasi = 'Pilihan dikosongkan.';
    notifyListeners();
  }

  void bersihkanNotifikasi() {
    _notifikasi = null;
  }

  // ------------------------------------------------------------ penyimpanan
  List<SavedBuild> get riwayat => repo.riwayat;

  bool simpan(String nama) {
    if (!_config.lengkap) {
      _notifikasi = 'Rakitan belum lengkap. Lengkapi seluruh langkah dahulu.';
      notifyListeners();
      return false;
    }
    repo.simpan(SavedBuild(
      nama: nama,
      config: _config,
      totalHarga: totalHarga,
      totalDayaWatt: totalDaya,
      rekomendasiPsuWatt: rekomendasiPsu,
      dibuatPada: DateTime.now(),
    ));
    _notifikasi = 'Rakitan "$nama" tersimpan.';
    notifyListeners();
    return true;
  }

  void muatRakitan(BuildConfig config) {
    _config = config;
    _langkah = 0;
    _notifikasi = 'Rakitan dimuat ke konfigurator.';
    notifyListeners();
  }
}
