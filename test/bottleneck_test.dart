import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rigcraft/models/build_config.dart';
import 'package:rigcraft/models/constraint_result.dart';
import 'package:rigcraft/models/pc_component.dart';
import 'package:rigcraft/services/constraint_engine.dart';

void main() {
  const e = ConstraintEngine();
  late List<PcComponent> komponen;

  setUpAll(() {
    final mentah = File('assets/data/catalog.json').readAsStringSync();
    final data = jsonDecode(mentah) as Map<String, dynamic>;
    komponen = (data['komponen'] as List)
        .map((k) => PcComponent.fromJson(k as Map<String, dynamic>))
        .toList();
  });

  PcComponent cpuDengan(String potongan) => komponen.firstWhere(
    (k) => k.type == ComponentType.cpu && k.nama.contains(potongan),
  );
  PcComponent gpuDengan(String potongan) => komponen.firstWhere(
    (k) => k.type == ComponentType.gpu && k.nama.contains(potongan),
  );

  group('Aturan 10 keseimbangan prosesor dan kartu grafis', () {
    test('prosesor kelas 8 dengan kartu kelas 10 diperingatkan', () {
      final r = e.periksaBottleneck(cpuDengan('9600X'), gpuDengan('5090'));
      expect(r.status, CompatStatus.peringatan);
      expect(r.alasanUtama!.kode, 'R10');
      expect(r.alasanUtama!.pesan, contains('Prosesor membatasi'));
      expect(r.alasanUtama!.fatal, isFalse);
    });

    test('prosesor kelas 10 dengan kartu kelas 9 seimbang', () {
      final r = e.periksaBottleneck(cpuDengan('9800X3D'), gpuDengan('5080'));
      expect(r.status, CompatStatus.kompatibel);
    });

    test('prosesor kelas 7 dengan kartu kelas 4 seimbang', () {
      final r = e.periksaBottleneck(
        cpuDengan('Core Ultra 5 225'),
        gpuDengan('RTX 5050'),
      );
      expect(r.status, CompatStatus.kompatibel);
    });

    test('prosesor kelas 10 dengan kartu kelas 2 diperingatkan berlebihan', () {
      final r = e.periksaBottleneck(
        cpuDengan('9800X3D'),
        gpuDengan('RTX 3050'),
      );
      expect(r.status, CompatStatus.peringatan);
      expect(r.alasanUtama!.pesan, contains('terlalu lemah'));
    });

    test('tanpa angka tier, aturan tidak menebak', () {
      const cpu = PcComponent(
        type: ComponentType.cpu,
        id: 'a',
        nama: 'Tanpa tier',
        harga: 1,
      );
      const gpu = PcComponent(
        type: ComponentType.gpu,
        id: 'b',
        nama: 'Tanpa tier',
        harga: 1,
      );
      expect(e.periksaBottleneck(cpu, gpu).status, CompatStatus.kompatibel);
    });

    test('aturan menyala saat memilih kartu grafis di katalog nyata', () {
      final cpu = cpuDengan('9600X');
      final gpu = gpuDengan('5090');
      final cfg = BuildConfig(cpu: cpu);
      final hasil = e.periksa(gpu, cfg);
      expect(hasil.status, CompatStatus.peringatan);
      expect(hasil.alasan.any((a) => a.kode == 'R10'), isTrue);
      expect(hasil.bolehDipilih, isTrue, reason: 'tetap boleh dipasang');
    });
  });

  group('Data performa di katalog', () {
    test('setiap kartu grafis punya kelas performa', () {
      final gpu = komponen.where((k) => k.type == ComponentType.gpu);
      expect(gpu.every((k) => k.tierGaming != null), isTrue);
    });

    test('prosesor punya kelas performa kecuali APU tanpa uji', () {
      final cpu = komponen.where((k) => k.type == ComponentType.cpu).toList();
      final kosong = cpu.where((k) => k.tierGaming == null).toList();
      // Hanya APU yang tidak punya uji 1080p dengan kartu grafis terpisah.
      for (final k in kosong) {
        expect(
          k.nama.toUpperCase(),
          anyOf(contains('8600G'), contains('8700G')),
          reason: '${k.nama} kehilangan kelas performa',
        );
      }
    });

    test('skala tier berada di 1 sampai 10', () {
      for (final k in komponen) {
        if (k.tierGaming == null) continue;
        expect(k.tierGaming, inInclusiveRange(1, 10), reason: k.nama);
      }
    });
  });

  group('Rakitan DDR4 bisa diselesaikan', () {
    test('prosesor AM4 tersedia dan cocok papan AM4', () {
      final cpu = komponen.where(
        (k) => k.type == ComponentType.cpu && k.socketType == 'AM4',
      );
      expect(cpu, isNotEmpty);

      final mb = komponen.firstWhere(
        (k) => k.type == ComponentType.motherboard && k.socketType == 'AM4',
      );
      for (final k in cpu) {
        expect(
          e.periksa(k, BuildConfig(motherboard: mb)).bolehDipilih,
          isTrue,
          reason: '${k.nama} seharusnya masuk ke ${mb.nama}',
        );
      }
    });

    test('prosesor LGA1700 tersedia dan cocok papan LGA1700 DDR4', () {
      final cpu = komponen.where(
        (k) => k.type == ComponentType.cpu && k.socketType == 'LGA1700',
      );
      expect(cpu, isNotEmpty);
      final mb = komponen.firstWhere(
        (k) =>
            k.type == ComponentType.motherboard &&
            k.socketType == 'LGA1700' &&
            k.ramType == 'DDR4',
      );
      for (final k in cpu) {
        expect(
          e.periksa(k, BuildConfig(motherboard: mb)).bolehDipilih,
          isTrue,
          reason: '${k.nama} seharusnya masuk ke ${mb.nama}',
        );
      }
    });

    test('rakitan DDR4 lengkap bisa diisi sampai delapan slot', () {
      final cpu = komponen.firstWhere(
        (k) => k.type == ComponentType.cpu && k.nama.contains('Ryzen 5 5600'),
      );
      final mb = komponen.firstWhere(
        (k) => k.type == ComponentType.motherboard && k.socketType == 'AM4',
      );
      final ram = komponen.firstWhere(
        (k) => k.type == ComponentType.ram && k.ramType == 'DDR4',
      );
      final ssd = komponen.firstWhere(
        (k) => k.type == ComponentType.storage && k.pcieGen == 3,
      );
      final casing = komponen.firstWhere((k) => k.type == ComponentType.casing);
      final gpu = komponen.firstWhere(
        (k) => k.type == ComponentType.gpu && k.tdpWatt != null,
      );
      final cooler = komponen.firstWhere(
        (k) => k.type == ComponentType.cooler && k.pendinginUdara,
      );
      final psu = komponen.firstWhere((k) => k.type == ComponentType.psu);

      final cfg = BuildConfig(
        cpu: cpu,
        motherboard: mb,
        ram: [ram],
        storage: [ssd],
        casing: casing,
        gpu: gpu,
        cooler: cooler,
        psu: psu,
      );

      expect(cfg.lengkap, isTrue, reason: 'delapan slot terisi');
      // Setiap komponen harus bisa dipasang pada konfigurasi ini.
      for (final k in cfg.semuaKomponen) {
        expect(
          e.periksa(k, cfg).status,
          isNot(CompatStatus.tidakKompatibel),
          reason: '${k.nama} ditolak di rakitan DDR4',
        );
      }
    });

    test('setiap prosesor DDR4 punya papan yang menerimanya', () {
      final papan = komponen
          .where((k) => k.type == ComponentType.motherboard)
          .toList();
      final cpuDdr4 = komponen.where(
        (k) =>
            k.type == ComponentType.cpu &&
            const {'AM4', 'LGA1700', 'LGA1200'}.contains(k.socketType),
      );
      for (final k in cpuDdr4) {
        final cocok = papan.any(
          (mb) =>
              mb.socketType == k.socketType &&
              e.periksa(k, BuildConfig(motherboard: mb)).bolehDipilih,
        );
        expect(cocok, isTrue, reason: '${k.nama} tidak punya papan');
      }
    });
  });
}
