import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rigcraft/data/component_repository.dart';
import 'package:rigcraft/models/build_config.dart';
import 'package:rigcraft/models/pc_component.dart';
import 'package:rigcraft/providers/auth_provider.dart';
import 'package:rigcraft/providers/configurator_provider.dart';
import 'package:rigcraft/screens/beranda_screen.dart';
import 'package:rigcraft/screens/jelajah_screen.dart';
import 'package:rigcraft/screens/masuk_screen.dart';
import 'package:rigcraft/screens/penyusun_screen.dart';
import 'package:rigcraft/theme/app_theme.dart';

List<PcComponent> katalogUji() => const [
  PcComponent(
    type: ComponentType.cpu,
    id: 'cpu-amd',
    nama: 'AMD Ryzen 5 9600X',
    harga: 3450000,
    socketType: 'AM5',
    coreCount: 6,
    baseTdpWatt: 65,
    peakTdpWatt: 105,
    ramType: 'DDR5',
    maxRamSpeed: 5600,
  ),
  PcComponent(
    type: ComponentType.cpu,
    id: 'cpu-intel',
    nama: 'Intel Core i5-14600K',
    harga: 3900000,
    socketType: 'LGA1700',
    coreCount: 14,
    baseTdpWatt: 125,
    peakTdpWatt: 181,
    ramType: 'DDR5',
    maxRamSpeed: 5600,
  ),
  PcComponent(
    type: ComponentType.cpu,
    id: 'cpu-intel2',
    nama: 'Intel Core i3-14100',
    harga: 1900000,
    socketType: 'LGA1700',
    coreCount: 4,
    baseTdpWatt: 58,
    peakTdpWatt: 110,
    ramType: 'DDR5',
    maxRamSpeed: 4800,
  ),
  PcComponent(
    type: ComponentType.motherboard,
    id: 'mb-am5',
    nama: 'MSI B650 Tomahawk',
    harga: 2900000,
    socketType: 'AM5',
    formFactor: 'ATX',
    ramType: 'DDR5',
    ramSlots: 4,
    maxRamSpeed: 6400,
  ),
  PcComponent(
    type: ComponentType.casing,
    id: 'case-nzxt',
    nama: 'NZXT H7 Flow',
    harga: 1615000,
    supportedFormFactors: 'ATX,mATX,ITX',
    maxGpuLengthMm: 400,
    maxCoolerHeightMm: 185,
    supportedRadiator: '120,240,360',
    psuFormFactor: 'ATX',
  ),
  PcComponent(
    type: ComponentType.psu,
    id: 'psu-650',
    nama: 'Corsair RM650x',
    harga: 1200000,
    wattage: 650,
    efficiency: '80+ Gold',
    psuFormFactor: 'ATX',
  ),
];

Widget bungkus({
  required Widget anak,
  AuthProvider? auth,
  ComponentRepository? repo,
  ConfiguratorProvider? prov,
}) {
  final r =
      repo ?? ComponentRepository(awal: katalogUji(), pakaiPenyimpanan: false);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: auth ?? AuthProvider()),
      ChangeNotifierProvider<ComponentRepository>.value(value: r),
      ChangeNotifierProvider<ConfiguratorProvider>.value(
        value: prov ?? ConfiguratorProvider(repository: r),
      ),
    ],
    child: MaterialApp(theme: bangunTema(), home: anak),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  /// Layar uji dibuat tinggi supaya isi ListView di bawah lipatan ikut dibangun.
  Future<void> layarTinggi(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('Revisi layar masuk', () {
    testWidgets('tidak menampilkan kredensial dan menyediakan tautan daftar', (
      tester,
    ) async {
      await tester.pumpWidget(bungkus(anak: const MasukScreen()));
      await tester.pumpAndSettle();

      expect(find.text('AKUN CONTOH'), findsNothing);
      expect(find.textContaining('user123'), findsNothing);
      expect(find.textContaining('admin123'), findsNothing);
      // Tombol guest dicabut: guest yang mencoba merakit dipulangkan ke sini,
      // jadi tombolnya tidak boleh ada lagi supaya tidak berputar balik.
      expect(find.text('Masuk sebagai Guest'), findsNothing);
      expect(find.text('Daftar'), findsOneWidget);
      expect(find.text('Belum punya akun?'), findsOneWidget);
    });
  });

  group('Revisi beranda', () {
    testWidgets('tanpa penomoran bagian dan judul rakitan rata tengah', (
      tester,
    ) async {
      await layarTinggi(tester);
      final auth = AuthProvider()..masukTamu();
      await tester.pumpWidget(bungkus(anak: const BerandaScreen(), auth: auth));
      await tester.pumpAndSettle();

      // Penomoran bagian sudah dihapus.
      expect(find.textContaining('01 —'), findsNothing);
      expect(find.textContaining('02 —'), findsNothing);
      expect(find.textContaining('03 —'), findsNothing);
      expect(find.text('MULAI'), findsNothing);
      expect(find.text('KATEGORI'), findsNothing);

      // Blok rakitan tersimpan dipertahankan; judul bagian sekarang rata kiri
      // mengikuti design system baru (SectionHeader), bukan rata tengah.
      final judul = find.text('Rakitan Yang Tersimpan');
      expect(judul, findsOneWidget);
      final kotak = tester.getRect(judul);
      final layar = tester.getRect(find.byType(BerandaScreen));
      expect(
        kotak.left - layar.left,
        lessThan(40),
        reason: 'judul menempel gutter kiri layar',
      );

      expect(find.text('Lihat selengkapnya'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });
  });

  group('Revisi bilah saring perakitan', () {
    testWidgets('menyediakan urutan dan saringan merek', (tester) async {
      await layarTinggi(tester);
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      final prov = ConfiguratorProvider(repository: repo)
        ..gantiMode(BuildMode.cpuFirst);
      await tester.pumpWidget(
        bungkus(anak: const PenyusunScreen(), repo: repo, prov: prov),
      );
      await tester.pumpAndSettle();

      // Enam pilihan urutan tampil.
      for (final label in [
        'Semua',
        'Harga terendah',
        'Harga tertinggi',
        'Best seller',
        'Cocok',
        'Pertimbangan',
      ]) {
        expect(find.text(label), findsWidgets, reason: 'chip $label');
      }

      // Lapis merek hanya memuat merek yang benar-benar ada.
      expect(
        find.text('Merek'),
        findsNothing,
        reason: 'label lapis memakai teks tersembunyi',
      );
      expect(find.text('AMD'), findsOneWidget);
      expect(find.text('Intel'), findsOneWidget);
    });

    testWidgets('saringan merek menyaring daftar', (tester) async {
      await layarTinggi(tester);
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      final prov = ConfiguratorProvider(repository: repo)
        ..gantiMode(BuildMode.cpuFirst);
      await tester.pumpWidget(
        bungkus(anak: const PenyusunScreen(), repo: repo, prov: prov),
      );
      await tester.pumpAndSettle();

      expect(find.text('AMD Ryzen 5 9600X'), findsOneWidget);
      expect(find.text('Intel Core i5-14600K'), findsOneWidget);

      await tester.tap(find.text('Intel'));
      await tester.pumpAndSettle();

      expect(find.text('AMD Ryzen 5 9600X'), findsNothing);
      expect(find.text('Intel Core i5-14600K'), findsOneWidget);
      expect(find.text('Intel Core i3-14100'), findsOneWidget);
    });

    testWidgets('urutan harga tertinggi membalik daftar', (tester) async {
      await layarTinggi(tester);
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      final prov = ConfiguratorProvider(repository: repo)
        ..gantiMode(BuildMode.cpuFirst);
      await tester.pumpWidget(
        bungkus(anak: const PenyusunScreen(), repo: repo, prov: prov),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Harga tertinggi'));
      await tester.pumpAndSettle();

      final atas = tester.getRect(find.text('Intel Core i5-14600K')).top;
      final bawah = tester.getRect(find.text('Intel Core i3-14100')).top;
      expect(atas, lessThan(bawah), reason: 'termahal harus di atas');
    });
  });

  group('Revisi bilah bawah perakitan', () {
    testWidgets('tiga tombol berurutan Lewati, Kembali, Lanjut', (
      tester,
    ) async {
      await layarTinggi(tester);
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      final prov = ConfiguratorProvider(repository: repo);
      await tester.pumpWidget(
        bungkus(anak: const PenyusunScreen(), repo: repo, prov: prov),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kembali ke dashboard'), findsOneWidget);

      final lewati = tester.getRect(
        find.widgetWithText(OutlinedButton, 'Lewati'),
      );
      final kembali = tester.getRect(
        find.widgetWithText(OutlinedButton, 'Kembali'),
      );
      final lanjut = tester.getRect(
        find.widgetWithText(FilledButton, 'Lanjut'),
      );

      expect(lewati.center.dx, lessThan(kembali.center.dx));
      expect(kembali.center.dx, lessThan(lanjut.center.dx));
      expect(
        (lewati.center.dy - lanjut.center.dy).abs(),
        lessThan(2),
        reason: 'ketiganya sebaris',
      );
    });

    testWidgets('tombol Kembali mati pada langkah pertama', (tester) async {
      await layarTinggi(tester);
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      final prov = ConfiguratorProvider(repository: repo);
      await tester.pumpWidget(
        bungkus(anak: const PenyusunScreen(), repo: repo, prov: prov),
      );
      await tester.pumpAndSettle();

      final tombol = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Kembali'),
      );
      expect(tombol.onPressed, isNull);
    });
  });

  group('Catu daya terkunci sampai komponen lain lengkap', () {
    test('bolehPilihPsu salah saat slot lain masih kosong', () {
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      final prov = ConfiguratorProvider(repository: repo);
      expect(prov.bolehPilihPsu, isFalse);
    });

    test('bolehPilihPsu benar setelah seluruh slot lain terisi', () {
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      final prov = ConfiguratorProvider(repository: repo);
      final k = {for (final c in katalogUji()) c.id: c};
      prov.muatRakitan(
        BuildConfig(
          casing: k['case-nzxt'],
          cpu: k['cpu-amd'],
          motherboard: k['mb-am5'],
          gpu: const PcComponent(
            type: ComponentType.gpu,
            id: 'gpu-1',
            nama: 'RTX 4060',
            harga: 4500000,
            vramGb: 8,
            tdpWatt: 115,
            lengthMm: 244,
          ),
          cooler: const PcComponent(
            type: ComponentType.cooler,
            id: 'cooler-1',
            nama: 'DeepCool AK400',
            harga: 650000,
            coolerType: 'Udara',
            maxTdpWatt: 220,
            heightMm: 155,
          ),
          ram: [
            const PcComponent(
              type: ComponentType.ram,
              id: 'ram-1',
              nama: 'G.Skill 32GB DDR5',
              harga: 1200000,
              ramType: 'DDR5',
              capacityGb: 32,
              speedMhz: 6000,
              modules: 2,
            ),
          ],
          storage: [
            const PcComponent(
              type: ComponentType.storage,
              id: 'ssd-1',
              nama: 'WD SN850X 1TB',
              harga: 1400000,
              capacityGb: 1000,
              readMbps: 7300,
              storageInterface: 'NVMe Gen4 x4',
            ),
          ],
          psu: k['psu-650'],
        ),
      );
      expect(prov.bolehPilihPsu, isTrue);
    });

    testWidgets('langkah catu daya menampilkan pesan terkunci', (tester) async {
      await layarTinggi(tester);
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      final prov = ConfiguratorProvider(repository: repo);
      await tester.pumpWidget(
        bungkus(anak: const PenyusunScreen(), repo: repo, prov: prov),
      );
      await tester.pumpAndSettle();

      // Lompat ke langkah catu daya (indeks terakhir pada Mode Estetika).
      prov.keLangkah(prov.langkahAktif.length - 1);
      await tester.pumpAndSettle();

      expect(find.text('PSU BELUM BISA DIPILIH'), findsOneWidget);
    });
  });

  group('Layar jelajah', () {
    testWidgets('tidak menampilkan status kecocokan', (tester) async {
      await layarTinggi(tester);
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      await tester.pumpWidget(
        bungkus(
          anak: const JelajahScreen(tipeAwal: ComponentType.cpu),
          repo: repo,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cocok'), findsNothing);
      expect(find.text('Tidak cocok'), findsNothing);
      expect(find.text('Pertimbangan'), findsNothing);
      expect(find.text('Harga terendah'), findsOneWidget);
      expect(find.text('AMD Ryzen 5 9600X'), findsOneWidget);
    });
  });
}
