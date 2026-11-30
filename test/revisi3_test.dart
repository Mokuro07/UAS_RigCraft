import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rigcraft/data/component_repository.dart';
import 'package:rigcraft/models/build_config.dart';
import 'package:rigcraft/models/constraint_result.dart';
import 'package:rigcraft/models/pc_component.dart';
import 'package:rigcraft/providers/configurator_provider.dart';
import 'package:rigcraft/services/constraint_engine.dart';
import 'package:rigcraft/theme/app_theme.dart';
import 'package:rigcraft/widgets/visual.dart';

const _cpu = PcComponent(
  type: ComponentType.cpu,
  id: 'cpu-a',
  nama: 'Prosesor A',
  harga: 3000000,
  socketType: 'AM5',
  coreCount: 6,
  baseTdpWatt: 65,
  peakTdpWatt: 105,
);

const _mbGen4 = PcComponent(
  type: ComponentType.motherboard,
  id: 'mb-gen4',
  nama: 'Papan PCIe 4',
  harga: 2500000,
  socketType: 'AM5',
  formFactor: 'ATX',
  ramType: 'DDR5',
  pcieGenGpu: 4,
  pcieGenSsd: 4,
);

const _mbGen3 = PcComponent(
  type: ComponentType.motherboard,
  id: 'mb-gen3',
  nama: 'Papan PCIe 3',
  harga: 1500000,
  socketType: 'AM5',
  formFactor: 'ATX',
  ramType: 'DDR4',
  pcieGenGpu: 3,
  pcieGenSsd: 3,
);

const _gpuGen5 = PcComponent(
  type: ComponentType.gpu,
  id: 'gpu-gen5',
  nama: 'Kartu PCIe 5',
  harga: 9000000,
  lengthMm: 300,
  tdpWatt: 250,
  pcieVersion: 5,
);

const _ssdGen4 = PcComponent(
  type: ComponentType.storage,
  id: 'ssd-gen4',
  nama: 'SSD PCIe 4',
  harga: 1500000,
  capacityGb: 1000,
  storageInterface: 'NVMe',
  pcieGen: 4,
);

List<PcComponent> _katalog() => const [
  _cpu,
  _mbGen4,
  _mbGen3,
  _gpuGen5,
  _ssdGen4,
  PcComponent(
    type: ComponentType.casing,
    id: 'cs-atx',
    nama: 'Casing ATX',
    harga: 900000,
    supportedFormFactors: 'ATX,Micro-ATX,Mini-ITX',
    maxGpuLengthMm: 380,
    maxCoolerHeightMm: 170,
  ),
  PcComponent(
    type: ComponentType.cooler,
    id: 'cl-uji',
    nama: 'Pendingin Uji',
    harga: 600000,
    coolerType: 'Udara',
    heightMm: 155,
    maxTdpWatt: 180,
    heatpipeCount: 6,
    fanCount: 2,
    material: 'tembaga dan aluminium',
    dayaSerapWatt: 200,
  ),
  PcComponent(
    type: ComponentType.ram,
    id: 'ram-a',
    nama: 'Memori A',
    harga: 1200000,
    ramType: 'DDR5',
    capacityGb: 32,
    speedMhz: 6000,
  ),
  PcComponent(
    type: ComponentType.psu,
    id: 'psu-a',
    nama: 'PSU 750W',
    harga: 1100000,
    wattage: 750,
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const e = ConstraintEngine();

  group('Aturan PCIe lintas generasi', () {
    test('GPU PCIe 5 di slot PCIe 4 tetap boleh, tapi dipertimbangkan', () {
      final r = e.periksaPcieGpu(_gpuGen5, _mbGen4);
      expect(r.status, CompatStatus.peringatan);
      expect(r.alasanUtama!.kode, 'R8');
      expect(r.alasanUtama!.fatal, isFalse);
      expect(r.alasanUtama!.pesan, contains('Gen4'));
    });

    test('GPU yang lebih tua dari slot tidak diberi catatan', () {
      expect(
        e.periksaPcieGpu(_gpuGen5, _mbGen3).status,
        CompatStatus.peringatan,
      );
      const gpuGen3 = PcComponent(
        type: ComponentType.gpu,
        id: 'gpu-lama',
        nama: 'Kartu PCIe 3',
        harga: 1000000,
        pcieVersion: 3,
      );
      expect(
        e.periksaPcieGpu(gpuGen3, _mbGen4).status,
        CompatStatus.kompatibel,
      );
    });

    test('SSD PCIe 4 di slot PCIe 3 dipertimbangkan, bukan ditolak', () {
      final r = e.periksaPcieSsd(_ssdGen4, _mbGen3);
      expect(r.status, CompatStatus.peringatan);
      expect(r.alasanUtama!.kode, 'R9');
      expect(r.alasanUtama!.pesan, contains('Kecepatan SSD'));
    });

    test('SSD PCIe 4 di slot PCIe 4 lolos', () {
      expect(
        e.periksaPcieSsd(_ssdGen4, _mbGen4).status,
        CompatStatus.kompatibel,
      );
    });
  });

  group('Pendingin memakai angka serap terukur', () {
    test('dayaSerapWatt dipakai menggantikan klaim TDP', () {
      const cpuPanas = PcComponent(
        type: ComponentType.cpu,
        id: 'cpu-panas',
        nama: 'Prosesor Panas',
        harga: 1,
        peakTdpWatt: 190,
      );
      const cooler = PcComponent(
        type: ComponentType.cooler,
        id: 'cl-x',
        nama: 'Pendingin X',
        harga: 1,
        coolerType: 'Udara',
        maxTdpWatt: 250,
        dayaSerapWatt: 180,
        heatpipeCount: 4,
      );
      final r = e.periksaTermal(cooler, cpuPanas);
      expect(
        r.status,
        CompatStatus.tidakKompatibel,
        reason: 'klaim 250 W, hasil uji 180 W, prosesor 190 W',
      );
      expect(r.alasanUtama!.terperinci, contains('4 heatpipe'));
    });
  });

  group('Daya sistem', () {
    test('rincian daya memuat periferal di luar komponen inti', () {
      final repo = ComponentRepository(
        awal: _katalog(),
        pakaiPenyimpanan: false,
      );
      final p = ConfiguratorProvider(repository: repo)
        ..pilih(_cpu)
        ..pilih(_gpuGen5);

      final label = p.rincianDaya.map((b) => b.$1).toList();
      expect(label, contains('Prosesor'));
      expect(label, contains('Kartu grafis'));
      expect(label, contains('Monitor, keyboard, mouse'));

      // 105 + 250 + 80 dasar + 40 periferal
      expect(p.dayaSistem, 475);
    });

    test('periferal bisa dimatikan', () {
      final repo = ComponentRepository(
        awal: _katalog(),
        pakaiPenyimpanan: false,
      );
      final p = ConfiguratorProvider(repository: repo)
        ..pilih(_cpu)
        ..pilih(_gpuGen5)
        ..aturPeriferal(0);
      expect(p.dayaSistem, 435);
      expect(p.rekomendasiPsuSistem, e.rekomendasiPsu(435));
    });
  });

  group('Rakitan bertahan setelah keluar akun', () {
    test('rakitan dipulihkan pada sesi berikutnya', () async {
      final repo = ComponentRepository(
        awal: _katalog(),
        pakaiPenyimpanan: false,
      );
      final pertama = ConfiguratorProvider(repository: repo)
        ..pilih(_cpu)
        ..pilih(_mbGen4)
        ..keLangkah(2);

      // Menunggu penyimpanan otomatis selesai.
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(pertama.config.cpu, isNotNull);

      // Provider baru meniru aplikasi yang dibuka ulang setelah keluar akun.
      final kedua = ConfiguratorProvider(repository: repo);
      expect(kedua.config.cpu, isNull, reason: 'awalnya kosong');
      await kedua.pulihkanSesiTerakhir();

      expect(kedua.config.cpu?.id, 'cpu-a');
      expect(kedua.config.motherboard?.id, 'mb-gen4');
      expect(kedua.langkah, 2);
    });

    test('komponen yang sudah hilang dari katalog dilewati', () async {
      final repo = ComponentRepository(
        awal: _katalog(),
        pakaiPenyimpanan: false,
      );
      final p = ConfiguratorProvider(repository: repo);
      final cfg = BuildConfig.dariJson(
        {
          'mode': 'cpuFirst',
          'cpu': 'cpu-a',
          'gpu': 'gpu-sudah-tidak-ada',
          'periferalWatt': 25,
        },
        (id) {
          for (final k in repo.semua) {
            if (k.id == id) return k;
          }
          return null;
        },
      );
      p.muatRakitan(cfg);
      expect(p.config.cpu?.id, 'cpu-a');
      expect(p.config.gpu, isNull);
      expect(p.config.periferalWatt, 25);
      expect(p.config.mode, BuildMode.cpuFirst);
    });
  });

  group('Tata letak baris spesifikasi', () {
    testWidgets('semua nilai mulai pada posisi yang sama', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: bangunTema(),
          home: const Scaffold(
            body: Column(
              children: [
                BarisSpesifikasi(label: 'Tipe', nilai: 'DDR5'),
                BarisSpesifikasi(
                  label: 'Kecepatan memori yang didukung papan induk',
                  nilai: '6000',
                ),
                BarisSpesifikasi(label: 'CAS latency', nilai: '30'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final x = tester
          .widgetList<Text>(find.byType(Text))
          .where((t) => ['DDR5', '6000', '30'].contains(t.data))
          .map((t) => tester.getTopLeft(find.text(t.data!)).dx)
          .toList();
      expect(x.length, 3);
      for (final dx in x) {
        expect(
          (dx - x.first).abs(),
          lessThan(0.5),
          reason: 'nilai harus sejajar, bukan menempel setelah label',
        );
      }
    });
  });
}
