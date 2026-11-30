import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rigcraft/models/build_config.dart';
import 'package:rigcraft/models/constraint_result.dart';
import 'package:rigcraft/models/pc_component.dart';
import 'package:rigcraft/services/constraint_engine.dart';

/// Menguji katalog yang benar-benar dipakai aplikasi pada kasus yang diminta
/// pemilik proyek: papan induk DDR4, SSD Gen3, dan kartu grafis lintas generasi.
void main() {
  late List<PcComponent> komponen;
  const e = ConstraintEngine();

  setUpAll(() {
    final mentah = File('assets/data/catalog.json').readAsStringSync();
    final data = jsonDecode(mentah) as Map<String, dynamic>;
    komponen = (data['komponen'] as List)
        .map((k) => PcComponent.fromJson(k as Map<String, dynamic>))
        .toList();
  });

  PcComponent satu(bool Function(PcComponent) syarat, String keterangan) {
    final hasil = komponen.where(syarat).toList();
    expect(hasil, isNotEmpty, reason: 'katalog harus punya $keterangan');
    return hasil.first;
  }

  group('Katalog punya pilihan DDR4 dan Gen3', () {
    test('ada papan induk DDR4 dengan jalur PCIe 3 dan 4', () {
      final ddr4 = komponen
          .where(
            (k) => k.type == ComponentType.motherboard && k.ramType == 'DDR4',
          )
          .toList();
      expect(ddr4.length, greaterThanOrEqualTo(5));
      expect(
        ddr4.any((k) => k.pcieGenGpu == 3),
        isTrue,
        reason: 'perlu papan PCIe 3 untuk menguji batas bandwidth',
      );
      expect(ddr4.any((k) => k.pcieGenGpu == 4), isTrue);
    });

    test('ada memori DDR4 dan penyimpanan PCIe Gen3', () {
      final ddr4 = komponen
          .where((k) => k.type == ComponentType.ram && k.ramType == 'DDR4')
          .toList();
      expect(ddr4.length, greaterThanOrEqualTo(4));

      final gen3 = komponen
          .where((k) => k.type == ComponentType.storage && k.pcieGen == 3)
          .toList();
      expect(gen3, isNotEmpty);
    });

    test('setiap kartu grafis punya generasi PCIe', () {
      final gpu = komponen.where((k) => k.type == ComponentType.gpu).toList();
      final kosong = gpu.where((k) => k.pcieVersion == null).toList();
      expect(
        kosong,
        isEmpty,
        reason: 'tanpa pcieVersion, aturan R8 tidak pernah berjalan',
      );
    });
  });

  group('Kombinasi nyata di katalog', () {
    test('papan DDR4 menerima memori DDR4 dan menolak DDR5', () {
      final mb = satu(
        (k) => k.type == ComponentType.motherboard && k.ramType == 'DDR4',
        'papan DDR4',
      );
      final ramDdr4 = satu(
        (k) => k.type == ComponentType.ram && k.ramType == 'DDR4',
        'memori DDR4',
      );
      final ramDdr5 = satu(
        (k) => k.type == ComponentType.ram && k.ramType == 'DDR5',
        'memori DDR5',
      );

      final cfg = BuildConfig(motherboard: mb);
      expect(
        e.periksa(ramDdr4, cfg).status,
        isNot(CompatStatus.tidakKompatibel),
      );
      expect(e.periksa(ramDdr5, cfg).status, CompatStatus.tidakKompatibel);
    });

    test('kartu PCIe 5 di papan PCIe 3 diberi catatan R8, bukan ditolak', () {
      final mb = satu(
        (k) =>
            k.type == ComponentType.motherboard &&
            k.pcieGenGpu == 3 &&
            k.ramType == 'DDR4',
        'papan PCIe 3',
      );
      final gpu = satu(
        (k) => k.type == ComponentType.gpu && k.pcieVersion == 5,
        'kartu PCIe 5',
      );

      final hasil = e.periksa(gpu, BuildConfig(motherboard: mb));
      expect(hasil.status, CompatStatus.peringatan);
      expect(hasil.alasanUtama!.kode, 'R8');
      expect(hasil.bolehDipilih, isTrue, reason: 'tetap boleh dipasang');
    });

    test('SSD Gen4 di papan berslot Gen3 diberi catatan R9', () {
      final mb = satu(
        (k) => k.type == ComponentType.motherboard && k.pcieGenSsd == 3,
        'papan berslot M.2 Gen3',
      );
      final ssd = satu(
        (k) => k.type == ComponentType.storage && k.pcieGen == 4,
        'SSD Gen4',
      );

      final hasil = e.periksa(ssd, BuildConfig(motherboard: mb));
      expect(hasil.status, CompatStatus.peringatan);
      expect(hasil.alasanUtama!.kode, 'R9');
      expect(hasil.bolehDipilih, isTrue);
    });
  });

  group('Detail pendingin', () {
    test('setiap pendingin menyebut jumlah heatpipe dan bahannya', () {
      final cooler = komponen
          .where((k) => k.type == ComponentType.cooler)
          .toList();
      expect(cooler, isNotEmpty);
      for (final k in cooler) {
        expect(k.material, isNotNull, reason: '${k.nama} tanpa material');
        if (k.pendinginUdara) {
          expect(
            k.heatpipeCount,
            isNotNull,
            reason: '${k.nama} pendingin udara tanpa jumlah heatpipe',
          );
        }
      }
    });

    test('angka serap tersedia untuk seluruh pendingin', () {
      final cooler = komponen
          .where((k) => k.type == ComponentType.cooler)
          .toList();
      expect(cooler.every((k) => k.dayaSerapWatt != null), isTrue);
    });
  });
}
