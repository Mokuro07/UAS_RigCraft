// Membuat rakitan siap pakai (bundle) yang benar-benar lolos Constraint Engine.
//
// Dijalankan sekali dari akar proyek:  dart run tool/gen_bundle.dart
// Skrip ini membaca assets/data/catalog.json, memilih kombinasi komponen yang
// lolos tujuh syarat kecocokan, lalu menuliskan daftar bundle ke berkas yang
// sama. Semua validasi memakai ConstraintEngine yang sama dengan aplikasi,
// bukan aturan yang ditulis ulang.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:rigcraft/models/build_config.dart';
import 'package:rigcraft/models/pc_component.dart';
import 'package:rigcraft/services/constraint_engine.dart';

const _berkas = 'assets/data/catalog.json';

class Spesifikasi {
  const Spesifikasi({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.deskripsi,
    required this.persen,
  });
  final String id;
  final String nama;
  final String kategori;
  final String deskripsi;

  /// 0 = paling murah, 1 = paling mahal.
  final double persen;
}

const _target = <Spesifikasi>[
  Spesifikasi(
    id: 'bundle-1',
    nama: 'Rakitan Hemat',
    kategori: 'Kerja & Kuliah',
    deskripsi:
        'Untuk tugas, kelas daring, dan pekerjaan kantor ringan. '
        'Seluruh komponen dipilih yang paling murah namun tetap lolos pemeriksaan.',
    persen: 0.0,
  ),
  Spesifikasi(
    id: 'bundle-2',
    nama: 'Gaming 1080p Lancar',
    kategori: 'Gaming 1080p',
    deskripsi:
        'Main gim modern di 1080p dengan setelan tinggi. Titik seimbang '
        'antara harga dan frame rate.',
    persen: 0.35,
  ),
  Spesifikasi(
    id: 'bundle-3',
    nama: 'Gaming 1440p Serius',
    kategori: 'Gaming 1440p',
    deskripsi:
        'Untuk monitor 1440p 144 Hz. Kartu grafis dan pendingin dipilih '
        'agar tidak menurunkan performa saat sesi panjang.',
    persen: 0.62,
  ),
  Spesifikasi(
    id: 'bundle-4',
    nama: 'Konten Kreator',
    kategori: 'Kreator',
    deskripsi:
        'Penyuntingan video dan desain grafis. Memori besar dan '
        'penyimpanan cepat untuk berkas proyek.',
    persen: 0.72,
  ),
  Spesifikasi(
    id: 'bundle-5',
    nama: 'Rakitan Ringkas ITX',
    kategori: 'Ringkas',
    deskripsi:
        'Casing kecil yang tidak memakan meja. Seluruh komponen dipilih '
        'agar tetap muat dan tidak kepanasan.',
    persen: 0.45,
  ),
  Spesifikasi(
    id: 'bundle-6',
    nama: 'Workstation Data',
    kategori: 'Kerja Berat',
    deskripsi:
        'Untuk kompilasi, simulasi, dan pengolahan data. Prioritas pada '
        'jumlah inti dan keandalan catu daya.',
    persen: 0.90,
  ),
];

PcComponent? _pilih(
  List<PcComponent> daftar,
  double persen, {
  bool Function(PcComponent)? syarat,
}) {
  final layak = syarat == null ? daftar : daftar.where(syarat).toList();
  if (layak.isEmpty) return null;
  final i = (persen * (layak.length - 1)).round().clamp(0, layak.length - 1);
  return layak[i];
}

/// Memilih kandidat mulai dari [persen], lalu turun ke yang lebih murah bila
/// kombinasi gagal.
PcComponent? _cari(
  List<PcComponent> daftar,
  double persen,
  bool Function(PcComponent) syarat,
) {
  final layak = daftar.where(syarat).toList();
  if (layak.isEmpty) return null;
  final awal = (persen * (layak.length - 1)).round().clamp(0, layak.length - 1);
  for (var d = 0; d < layak.length; d++) {
    for (final i in [awal - d, awal + d]) {
      if (i >= 0 && i < layak.length) return layak[i];
    }
  }
  return null;
}

void main() {
  final mentah = File(_berkas).readAsStringSync();
  final data = jsonDecode(mentah) as Map<String, dynamic>;
  final semua = (data['komponen'] as List)
      .map((e) => PcComponent.fromJson(e as Map<String, dynamic>))
      .toList();

  // Urutkan menurut kelas performa, bukan harga. Harga katalog sebagian besar
  // berupa median kategori, sehingga mengurutkan menurut harga membuat banyak
  // komponen bernilai sama dan pilihan antar-bundle jadi seragam.
  int kunci(PcComponent c) => switch (c.type) {
    ComponentType.cpu => (c.coreCount ?? 0) * 1000 + (c.peakTdpWatt ?? 0),
    ComponentType.gpu => (c.vramGb ?? 0) * 10000 + (c.tdpWatt ?? 0),
    ComponentType.ram => (c.capacityGb ?? 0) * 1000 + (c.speedMhz ?? 0) ~/ 100,
    ComponentType.storage =>
      (c.capacityGb ?? 0) * 10 + (c.readMbps ?? 0) ~/ 1000,
    ComponentType.psu => c.wattage ?? 0,
    ComponentType.cooler => c.maxTdpWatt ?? 0,
    ComponentType.casing => c.maxGpuLengthMm ?? 0,
    ComponentType.motherboard =>
      (c.ramSlots ?? 0) * 100 + (c.maxRamSpeed ?? 0) ~/ 100,
  };

  final per = <ComponentType, List<PcComponent>>{
    for (final t in ComponentType.values)
      t: semua.where((c) => c.type == t).toList()
        ..sort((a, b) => kunci(a).compareTo(kunci(b))),
  };

  const engine = ConstraintEngine();
  final bundles = <Map<String, dynamic>>[];
  final gagal = <String>[];

  for (final s in _target) {
    Map<String, dynamic>? hasil;
    // Geser persentil sedikit bila kombinasi tidak ketemu.
    for (final geser in [0.0, -0.06, 0.06, -0.12, 0.12, -0.2, 0.2]) {
      final p = (s.persen + geser).clamp(0.02, 0.98);
      final cpu = _pilih(per[ComponentType.cpu]!, p);
      if (cpu == null) continue;

      final mb = _cari(
        per[ComponentType.motherboard]!,
        p,
        (c) => c.socketType == cpu.socketType && c.ramType == cpu.ramType,
      );
      if (mb == null) continue;

      final casing = _cari(
        per[ComponentType.casing]!,
        0.0,
        (c) =>
            c.formFactors.contains(mb.formFactor) &&
            (c.maxGpuLengthMm ?? 0) > 200 &&
            (c.maxCoolerHeightMm ?? 0) > 100,
      );
      if (casing == null) continue;

      final cooler = _cari(
        per[ComponentType.cooler]!,
        0.0,
        (c) =>
            (c.maxTdpWatt ?? 0) >= (cpu.peakTdpWatt ?? 0) &&
            (c.heightMm ?? 0) <= (casing.maxCoolerHeightMm ?? 0),
      );
      if (cooler == null) continue;

      final gpu = _cari(
        per[ComponentType.gpu]!,
        p,
        (c) => (c.lengthMm ?? 0) + 15 <= (casing.maxGpuLengthMm ?? 0),
      );
      if (gpu == null) continue;

      final ram = _cari(
        per[ComponentType.ram]!,
        0.0,
        (c) => c.ramType == mb.ramType,
      );
      if (ram == null) continue;

      final storage = _pilih(per[ComponentType.storage]!, 0.0);
      if (storage == null) continue;

      final daya = engine.dayaTotal(cpu: cpu, gpu: gpu);
      final rekomendasi = engine.rekomendasiPsu(daya);
      final psu = _cari(
        per[ComponentType.psu]!,
        0.0,
        (c) => (c.wattage ?? 0) >= rekomendasi,
      );
      if (psu == null) continue;

      // Verifikasi akhir memakai mesin yang sama dengan aplikasi.
      final config = BuildConfig(
        mode: BuildMode.casingFirst,
        casing: casing,
        cpu: cpu,
        motherboard: mb,
        gpu: gpu,
        cooler: cooler,
        ram: [ram],
        storage: [storage],
        psu: psu,
      );
      final semuaLolos = config.semuaKomponen.every(
        (k) => engine.periksa(k, config).bolehDipilih,
      );
      if (!semuaLolos) continue;

      final total = config.semuaKomponen.fold<int>(0, (a, k) => a + k.harga);
      hasil = {
        'id': s.id,
        'nama': s.nama,
        'kategori': s.kategori,
        'deskripsi': s.deskripsi,
        'komponenIds': [
          for (final t in BuildConfig.stepCasingFirst)
            if (config.slot(t) != null) config.slot(t)!.id,
        ],
        'totalHarga': total,
        'daya': daya,
        'rekomendasiPsu': rekomendasi,
      };
      stdout.writeln(
        '${s.nama}: ${config.semuaKomponen.length} komponen, '
        'Rp$total, $daya W / PSU $rekomendasi W',
      );
      break;
    }
    if (hasil != null) {
      bundles.add(hasil);
    } else {
      gagal.add(s.nama);
    }
  }

  data['bundle'] = bundles;
  File(
    _berkas,
  ).writeAsStringSync(const JsonEncoder.withIndent(' ').convert(data));
  stdout.writeln('\nbundle ditulis: ${bundles.length}');
  if (gagal.isNotEmpty) {
    stdout.writeln('gagal: ${gagal.join(', ')}');
    exitCode = 1;
  }
  final harga = bundles.map((b) => b['totalHarga'] as int).toList();
  if (harga.isNotEmpty) {
    stdout.writeln(
      'rentang harga: Rp${harga.reduce(math.min)} - '
      'Rp${harga.reduce(math.max)}',
    );
  }
}
