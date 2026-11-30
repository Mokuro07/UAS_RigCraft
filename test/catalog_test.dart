import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rigcraft/models/build_config.dart';
import 'package:rigcraft/models/bundle.dart';
import 'package:rigcraft/models/pc_component.dart';
import 'package:rigcraft/services/constraint_engine.dart';

/// Memeriksa berkas katalog yang benar-benar dipakai aplikasi.
///
/// Uji ini menangkap katalog yang rusak sebelum aplikasi dibuka: kolom teknis
/// kosong, id ganda, gambar hilang, atau bundle yang tidak lolos pemeriksaan.
void main() {
  late Map<String, dynamic> data;
  late List<PcComponent> komponen;
  late List<Bundle> bundle;

  setUpAll(() {
    final mentah = File('assets/data/catalog.json').readAsStringSync();
    data = jsonDecode(mentah) as Map<String, dynamic>;
    komponen = (data['komponen'] as List)
        .map((e) => PcComponent.fromJson(e as Map<String, dynamic>))
        .toList();
    bundle = (data['bundle'] as List? ?? const [])
        .map((e) => Bundle.fromJson(e as Map<String, dynamic>))
        .toList();
  });

  /// Kolom wajib per jenis, sama dengan yang dibutuhkan Constraint Engine.
  Map<ComponentType, List<bool Function(PcComponent)>> wajib = {
    ComponentType.casing: [
      (c) => (c.supportedFormFactors ?? '').isNotEmpty,
      (c) => (c.maxGpuLengthMm ?? 0) > 0,
      (c) => (c.maxCoolerHeightMm ?? 0) > 0,
      (c) => (c.psuFormFactor ?? '').isNotEmpty,
    ],
    ComponentType.cpu: [
      (c) => (c.socketType ?? '').isNotEmpty,
      (c) => (c.coreCount ?? 0) > 0,
      (c) => (c.baseTdpWatt ?? 0) > 0,
      (c) => (c.peakTdpWatt ?? 0) >= (c.baseTdpWatt ?? 0),
      (c) => (c.ramType ?? '').isNotEmpty,
    ],
    ComponentType.motherboard: [
      (c) => (c.socketType ?? '').isNotEmpty,
      (c) => (c.formFactor ?? '').isNotEmpty,
      (c) => (c.ramType ?? '').isNotEmpty,
      (c) => (c.ramSlots ?? 0) > 0,
    ],
    ComponentType.gpu: [
      (c) => (c.vramGb ?? 0) > 0,
      (c) => (c.tdpWatt ?? 0) > 0,
      (c) => (c.lengthMm ?? 0) > 0,
    ],
    ComponentType.cooler: [
      (c) => (c.coolerType ?? '').isNotEmpty,
      (c) => (c.maxTdpWatt ?? 0) > 0,
      (c) => (c.heightMm ?? 0) > 0,
    ],
    ComponentType.ram: [
      (c) => (c.ramType ?? '').isNotEmpty,
      (c) => (c.capacityGb ?? 0) > 0,
      (c) => (c.speedMhz ?? 0) > 0,
      (c) => (c.modules ?? 0) > 0,
    ],
    ComponentType.storage: [
      (c) => (c.capacityGb ?? 0) > 0,
      (c) => (c.readMbps ?? 0) > 0,
      (c) => (c.storageInterface ?? '').isNotEmpty,
    ],
    ComponentType.psu: [
      (c) => (c.wattage ?? 0) > 0,
      (c) => (c.efficiency ?? '').isNotEmpty,
      (c) => (c.psuFormFactor ?? '').isNotEmpty,
    ],
  };

  test('katalog berisi cukup banyak komponen dan delapan jenis', () {
    expect(komponen.length, greaterThanOrEqualTo(100));
    for (final t in ComponentType.values) {
      final n = komponen.where((c) => c.type == t).length;
      expect(n, greaterThanOrEqualTo(10), reason: 'jenis ${t.name} hanya $n');
    }
  });

  test('setiap komponen punya kolom wajib jenisnya', () {
    final rusak = <String>[];
    for (final c in komponen) {
      final aturan = wajib[c.type]!;
      for (var i = 0; i < aturan.length; i++) {
        if (!aturan[i](c)) rusak.add('${c.type.name}/${c.id} aturan ke-$i');
      }
    }
    expect(rusak, isEmpty, reason: rusak.take(10).join(', '));
  });

  test('id komponen unik dan harga masuk akal', () {
    final id = komponen.map((c) => c.id).toList();
    expect(id.toSet().length, id.length, reason: 'ada id ganda');
    for (final c in komponen) {
      expect(c.harga, greaterThan(0), reason: c.id);
      expect(c.harga, lessThan(100000000), reason: '${c.id} terlalu mahal');
    }
  });

  test('setiap komponen punya berkas gambar', () {
    final hilang = <String>[];
    for (final c in komponen) {
      final jalur = c.imageAsset;
      if (jalur == null || !File(jalur).existsSync()) {
        hilang.add(c.id);
      }
    }
    expect(
      hilang,
      isEmpty,
      reason: 'gambar hilang: ${hilang.take(8).join(', ')}',
    );
  });

  test('bundle lengkap delapan slot dan lolos Constraint Engine', () {
    expect(bundle, isNotEmpty, reason: 'belum ada bundle');
    const engine = ConstraintEngine();
    final peta = {for (final c in komponen) c.id: c};

    for (final b in bundle) {
      expect(
        b.idHilang(komponen),
        isEmpty,
        reason: '${b.nama} menunjuk id hilang',
      );
      final isi = b.komponenIds.map((id) => peta[id]!).toList();
      for (final t in ComponentType.values) {
        expect(
          isi.where((c) => c.type == t).length,
          1,
          reason: '${b.nama} tidak punya tepat satu ${t.name}',
        );
      }

      PcComponent? ambil(ComponentType t) {
        for (final c in isi) {
          if (c.type == t) return c;
        }
        return null;
      }

      final cfg = BuildConfig(
        casing: ambil(ComponentType.casing),
        cpu: ambil(ComponentType.cpu),
        motherboard: ambil(ComponentType.motherboard),
        gpu: ambil(ComponentType.gpu),
        cooler: ambil(ComponentType.cooler),
        ram: [ambil(ComponentType.ram)!],
        storage: [ambil(ComponentType.storage)!],
        psu: ambil(ComponentType.psu),
      );
      for (final k in cfg.semuaKomponen) {
        final r = engine.periksa(k, cfg);
        expect(
          r.bolehDipilih,
          isTrue,
          reason:
              '${b.nama}: ${k.nama} ditolak '
              '${r.alasan.map((a) => a.kode).join(",")}',
        );
      }
    }
  });

  test('metadata katalog menyebut sumber dan metode harga', () {
    final meta = data['meta'] as Map<String, dynamic>;
    expect(meta['sumber'], isNotNull);
    expect(meta['kurs'], isNotNull);
    expect(meta['metodeHarga'], isNotNull);
  });
}
