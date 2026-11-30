import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rigcraft/data/component_repository.dart';
import 'package:rigcraft/models/pc_component.dart';
import 'package:rigcraft/providers/configurator_provider.dart';

const _katalog = [
  PcComponent(
    type: ComponentType.casing,
    id: 'cs-atx',
    nama: 'Casing ATX',
    harga: 900000,
    supportedFormFactors: 'ATX,Micro-ATX',
    maxGpuLengthMm: 380,
    maxCoolerHeightMm: 170,
  ),
  PcComponent(
    type: ComponentType.casing,
    id: 'cs-itx',
    nama: 'Casing ITX',
    harga: 1200000,
    supportedFormFactors: 'Mini-ITX',
    maxGpuLengthMm: 300,
    maxCoolerHeightMm: 70,
  ),
  PcComponent(
    type: ComponentType.cpu,
    id: 'cpu-a',
    nama: 'Prosesor A',
    harga: 3000000,
    socketType: 'AM5',
    coreCount: 6,
    peakTdpWatt: 105,
  ),
  PcComponent(
    type: ComponentType.cpu,
    id: 'cpu-b',
    nama: 'Prosesor B',
    harga: 2000000,
    socketType: 'AM4',
    coreCount: 6,
    peakTdpWatt: 88,
  ),
  PcComponent(
    type: ComponentType.ram,
    id: 'ram-ddr5',
    nama: 'Memori DDR5',
    harga: 1500000,
    ramType: 'DDR5',
    capacityGb: 32,
    speedMhz: 6000,
  ),
  PcComponent(
    type: ComponentType.ram,
    id: 'ram-ddr4',
    nama: 'Memori DDR4',
    harga: 900000,
    ramType: 'DDR4',
    capacityGb: 16,
    speedMhz: 3200,
  ),
];

ComponentRepository _repo() =>
    ComponentRepository(awal: _katalog, pakaiPenyimpanan: false);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Rakitan disimpan per akun', () {
    test('akun berbeda tidak saling menimpa', () async {
      final repo = _repo();
      final p = ConfiguratorProvider(repository: repo);

      await p.gantiAkun('seva');
      p.pilih(_katalog[2]); // cpu-a
      await Future<void>.delayed(const Duration(milliseconds: 60));

      await p.gantiAkun('budi');
      expect(p.config.cpu, isNull, reason: 'budi mulai dari kosong');
      p.pilih(_katalog[3]); // cpu-b
      await Future<void>.delayed(const Duration(milliseconds: 60));

      await p.gantiAkun('seva');
      expect(p.config.cpu?.id, 'cpu-a', reason: 'rakitan seva kembali');

      await p.gantiAkun('budi');
      expect(p.config.cpu?.id, 'cpu-b');
    });

    test('guest punya ruang sendiri', () async {
      final repo = _repo();
      final p = ConfiguratorProvider(repository: repo);
      expect(p.akun, 'tamu');

      p.pilih(_katalog[2]);
      await Future<void>.delayed(const Duration(milliseconds: 60));

      await p.gantiAkun('seva');
      expect(p.config.cpu, isNull);

      await p.gantiAkun('tamu');
      expect(p.config.cpu?.id, 'cpu-a');
    });

    test('penyusun admin tidak menimpa rakitan pengguna', () async {
      final repo = _repo();
      ConfiguratorProvider(repository: repo).pilih(_katalog[2]);
      await Future<void>.delayed(const Duration(milliseconds: 60));

      // Draf bundle admin memakai provider tanpa simpan otomatis.
      final admin = ConfiguratorProvider(
        repository: repo,
        simpanOtomatis: false,
      );
      admin.pilih(_katalog[3]);
      await Future<void>.delayed(const Duration(milliseconds: 60));

      final baru = ConfiguratorProvider(repository: repo);
      await baru.pulihkanSesiTerakhir();
      expect(
        baru.config.cpu?.id,
        'cpu-a',
        reason: 'draf admin tidak boleh menggeser rakitan pengguna',
      );
    });
  });

  group('Faset saringan per jenis', () {
    test('casing menawarkan pilihan ukuran', () {
      final p = ConfiguratorProvider(repository: _repo());
      final faset = p.fasetTersedia(ComponentType.casing);
      expect(faset, containsAll(['ATX', 'Micro-ATX', 'Mini-ITX']));
      expect(ConfiguratorProvider.labelFaset(ComponentType.casing), 'Ukuran');
    });

    test('memori menawarkan tipe DDR', () {
      final p = ConfiguratorProvider(repository: _repo());
      expect(p.fasetTersedia(ComponentType.ram), containsAll(['DDR4', 'DDR5']));
    });

    test('prosesor menawarkan socket', () {
      final p = ConfiguratorProvider(repository: _repo());
      expect(p.fasetTersedia(ComponentType.cpu), containsAll(['AM4', 'AM5']));
    });

    test('kartu grafis tidak punya faset tambahan', () {
      final p = ConfiguratorProvider(repository: _repo());
      expect(p.fasetTersedia(ComponentType.gpu), isEmpty);
    });

    test('faset menyaring daftar kandidat', () {
      final p = ConfiguratorProvider(repository: _repo());
      expect(p.kandidatTerfilter(ComponentType.casing).length, 2);

      p.aturFaset('Mini-ITX');
      final hasil = p.kandidatTerfilter(ComponentType.casing);
      expect(hasil.length, 1);
      expect(hasil.single.id, 'cs-itx');

      p.aturFaset(null);
      expect(p.kandidatTerfilter(ComponentType.casing).length, 2);
    });
  });
}
