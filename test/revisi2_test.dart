import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rigcraft/models/build_config.dart';
import 'package:rigcraft/models/pc_component.dart';
import 'package:rigcraft/providers/auth_provider.dart';
import 'package:rigcraft/providers/configurator_provider.dart';
import 'package:rigcraft/data/component_repository.dart';
import 'package:rigcraft/screens/kerangka.dart';
import 'package:rigcraft/screens/masuk_screen.dart';
import 'package:rigcraft/screens/penyusun_screen.dart';
import 'package:rigcraft/widgets/daftar_komponen.dart';
import 'package:rigcraft/widgets/floating_nav_bar.dart';
import 'package:rigcraft/theme/app_theme.dart';

/// Katalog kecil yang cukup untuk menelusuri alur pemilihan.
List<PcComponent> _katalog() => [
  const PcComponent(
    type: ComponentType.casing,
    id: 'cs-atx',
    nama: 'Casing ATX',
    harga: 900000,
    supportedFormFactors: 'ATX,Micro-ATX,Mini-ITX',
    maxGpuLengthMm: 360,
    maxCoolerHeightMm: 170,
  ),
  const PcComponent(
    type: ComponentType.cpu,
    id: 'cpu-a',
    nama: 'Prosesor A',
    harga: 3000000,
    socketType: 'AM5',
    coreCount: 6,
    baseTdpWatt: 65,
    peakTdpWatt: 88,
  ),
  const PcComponent(
    type: ComponentType.motherboard,
    id: 'mb-a',
    nama: 'Papan A',
    harga: 2500000,
    socketType: 'AM5',
    formFactor: 'ATX',
    ramType: 'DDR5',
    maxRamSpeed: 6000,
  ),
  const PcComponent(
    type: ComponentType.gpu,
    id: 'gpu-a',
    nama: 'Kartu A',
    harga: 5000000,
    lengthMm: 300,
    tdpWatt: 200,
  ),
  const PcComponent(
    type: ComponentType.cooler,
    id: 'cl-a',
    nama: 'Pendingin A',
    harga: 500000,
    coolerType: 'Udara',
    heightMm: 150,
    maxTdpWatt: 200,
  ),
  const PcComponent(
    type: ComponentType.ram,
    id: 'ram-a',
    nama: 'Memori A',
    harga: 1200000,
    ramType: 'DDR5',
    capacityGb: 32,
    speedMhz: 6000,
  ),
  const PcComponent(
    type: ComponentType.storage,
    id: 'st-a',
    nama: 'Penyimpanan A',
    harga: 800000,
    capacityGb: 1000,
    storageInterface: 'NVMe',
  ),
  const PcComponent(
    type: ComponentType.psu,
    id: 'psu-a',
    nama: 'PSU A',
    harga: 900000,
    wattage: 750,
  ),
];

Widget _bungkus({
  required Widget anak,
  ComponentRepository? repo,
  ConfiguratorProvider? prov,
  AuthProvider? auth,
}) {
  final r =
      repo ?? ComponentRepository(awal: _katalog(), pakaiPenyimpanan: false);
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

PcComponent _ambil(ComponentRepository r, String id) =>
    r.semua.firstWhere((k) => k.id == id);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> layarTinggi(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('Pemilihan komponen', () {
    test('memilih tidak memindahkan langkah', () {
      final r = ComponentRepository(awal: _katalog(), pakaiPenyimpanan: false);
      final p = ConfiguratorProvider(repository: r);
      expect(p.langkah, 0);

      p.pilih(_ambil(r, 'cs-atx'));

      expect(p.config.casing, isNotNull);
      expect(
        p.langkah,
        0,
        reason: 'langkah hanya berpindah lewat tombol Lanjut',
      );
      expect(p.notifikasi, contains('Tekan Lanjut'));
    });

    test('mengetuk komponen yang sudah dipilih membatalkan pilihan', () {
      final r = ComponentRepository(awal: _katalog(), pakaiPenyimpanan: false);
      final p = ConfiguratorProvider(repository: r);
      final casing = _ambil(r, 'cs-atx');

      p.pilih(casing);
      expect(p.config.casing, isNotNull);

      p.pilih(casing);
      expect(p.config.casing, isNull, reason: 'ketukan kedua melepas pilihan');
      expect(p.notifikasi, contains('dilepas'));
      expect(p.langkah, 0);
    });

    test('mengganti komponen lain pada slot yang sama tidak membatalkan', () {
      final r = ComponentRepository(awal: _katalog(), pakaiPenyimpanan: false);
      final p = ConfiguratorProvider(repository: r);
      p.pilih(_ambil(r, 'cpu-a'));
      final lain = PcComponent(
        type: ComponentType.cpu,
        id: 'cpu-b',
        nama: 'Prosesor B',
        harga: 4000000,
        socketType: 'AM5',
        coreCount: 8,
        baseTdpWatt: 65,
        peakTdpWatt: 90,
      );
      p.pilih(lain);
      expect(p.config.cpu!.id, 'cpu-b');
    });
  });

  group('Urutan langkah', () {
    test('PSU selalu langkah terakhir di kedua mode', () {
      final p = ConfiguratorProvider(
        repository: ComponentRepository(
          awal: _katalog(),
          pakaiPenyimpanan: false,
        ),
      );
      expect(p.langkahAktif.last, ComponentType.psu, reason: 'Mode Estetika');

      p.gantiMode(BuildMode.cpuFirst);
      expect(p.langkahAktif.last, ComponentType.psu, reason: 'Mode Kebutuhan');

      p.gantiMode(BuildMode.casingFirst);
      expect(p.langkahAktif.last, ComponentType.psu);
    });

    test('casing tepat sebelum PSU pada Mode Kebutuhan', () {
      final p = ConfiguratorProvider(
        repository: ComponentRepository(
          awal: _katalog(),
          pakaiPenyimpanan: false,
        ),
      )..gantiMode(BuildMode.cpuFirst);
      final urutan = p.langkahAktif;
      expect(urutan[urutan.length - 2], ComponentType.casing);
    });

    test('langkahBelumTerisi menunjuk slot pertama yang kosong', () {
      final r = ComponentRepository(awal: _katalog(), pakaiPenyimpanan: false);
      final p = ConfiguratorProvider(repository: r);
      expect(p.langkahBelumTerisi, 0);

      p.pilih(_ambil(r, 'cs-atx'));
      expect(p.langkahBelumTerisi, 1);

      p.pilih(_ambil(r, 'cpu-a'));
      expect(p.langkahBelumTerisi, 2);
    });
  });

  group('Halaman PSU', () {
    testWidgets('menampilkan tombol menuju halaman yang belum diisi', (
      tester,
    ) async {
      await layarTinggi(tester);
      final r = ComponentRepository(awal: _katalog(), pakaiPenyimpanan: false);
      final p = ConfiguratorProvider(repository: r)
        ..keLangkah(p0(r).length - 1);

      await tester.pumpWidget(
        _bungkus(anak: const PenyusunScreen(), repo: r, prov: p),
      );
      await tester.pumpAndSettle();

      expect(find.text('PSU BELUM BISA DIPILIH'), findsOneWidget);
      expect(find.text('Kembali ke langkah pertama'), findsOneWidget);
      expect(
        find.textContaining('Kembali ke halaman yang belum diisi'),
        findsOneWidget,
      );
    });

    testWidgets('tombol tersebut melompat ke langkah kosong pertama', (
      tester,
    ) async {
      await layarTinggi(tester);
      final r = ComponentRepository(awal: _katalog(), pakaiPenyimpanan: false);
      final p = ConfiguratorProvider(repository: r);
      p.pilih(_ambil(r, 'cs-atx')); // langkah 0 terisi, langkah 1 masih kosong
      p.keLangkah(p0(r).length - 1);

      await tester.pumpWidget(
        _bungkus(anak: const PenyusunScreen(), repo: r, prov: p),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.textContaining('Kembali ke halaman yang belum diisi'),
      );
      await tester.pumpAndSettle();

      expect(p.langkah, 1);
    });
  });

  group('Kartu komponen', () {
    const ram = PcComponent(
      type: ComponentType.ram,
      id: 'ram-x',
      nama: 'ADATA XPG Lancer 32GB',
      harga: 1200000,
      ramType: 'DDR5',
      capacityGb: 32,
      speedMhz: 6000,
      ketersediaan: 'Habis',
      spesifikasiLengkap: {
        'Tipe memori': 'DDR5',
        'Kecepatan (MT/s)': '6000',
        'CAS latency': '30',
      },
    );

    testWidgets(
      'kartu jelajah menampilkan status stok, bukan tulisan estimasi',
      (tester) async {
        await layarTinggi(tester);
        final r = ComponentRepository(awal: [ram], pakaiPenyimpanan: false);
        await tester.pumpWidget(
          _bungkus(
            anak: Scaffold(
              body: Consumer<ConfiguratorProvider>(
                builder: (ctx, prov, _) =>
                    DaftarKomponen(tipe: ComponentType.ram, modeJelajah: true),
              ),
            ),
            repo: r,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Habis'), findsOneWidget);
        expect(find.text('estimasi'), findsNothing);
        expect(find.text('harga toko'), findsNothing);
        expect(find.text('Detail spesifikasi'), findsOneWidget);
      },
    );

    testWidgets('sheet detail menampilkan spesifikasi lengkap', (tester) async {
      await layarTinggi(tester);
      final r = ComponentRepository(awal: [ram], pakaiPenyimpanan: false);
      await tester.pumpWidget(
        _bungkus(
          anak: Scaffold(
            body: Consumer<ConfiguratorProvider>(
              builder: (ctx, prov, _) =>
                  DaftarKomponen(tipe: ComponentType.ram, modeJelajah: true),
            ),
          ),
          repo: r,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Detail spesifikasi'));
      await tester.pumpAndSettle();

      expect(find.text('CAS latency'), findsOneWidget);
      expect(find.text('30'), findsOneWidget);
      expect(find.text('Kecepatan (MT/s)'), findsOneWidget);
      expect(find.text('Ketersediaan'), findsOneWidget);
    });
  });

  group('Pembatasan guest', () {
    testWidgets('layar masuk tidak lagi menyediakan tombol guest', (
      tester,
    ) async {
      await tester.pumpWidget(_bungkus(anak: const MasukScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Masuk sebagai Guest'), findsNothing);
    });

    testWidgets('guest hanya mendapat tab Beranda dan Profil', (tester) async {
      final auth = AuthProvider()..masukTamu();
      await tester.pumpWidget(_bungkus(anak: const Kerangka(), auth: auth));
      await tester.pumpAndSettle();

      // Nav melayang baru hanya menampilkan label pada tab aktif, jadi
      // daftar tab diperiksa dari data nav-nya, bukan dari teks di layar.
      final nav = tester.widget<FloatingNavBar>(find.byType(FloatingNavBar));
      expect(nav.item.map((e) => e.label), ['Beranda', 'Profil']);
    });

    testWidgets('guest yang menekan Mulai rakit dipulangkan ke layar masuk', (
      tester,
    ) async {
      await layarTinggi(tester);
      final auth = AuthProvider()..masukTamu();
      await tester.pumpWidget(_bungkus(anak: const Kerangka(), auth: auth));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mulai rakit'));
      await tester.pumpAndSettle();

      expect(auth.sudahMasuk, isFalse, reason: 'sesi guest ditutup');
      expect(auth.pesanGalat, contains('Masuk dulu'));
      expect(
        find.text('Masuk'),
        findsWidgets,
        reason: 'kembali ke layar masuk',
      );
    });

    testWidgets('pengguna biasa tetap bisa membuka perakitan', (tester) async {
      await layarTinggi(tester);
      final auth = AuthProvider()..masukTamu();
      // Naikkan peran menjadi pengguna biasa lewat jalur resmi.
      await auth.daftar(
        nama: 'Seva',
        pengguna: 'seva',
        sandi: 'rahasia1',
        ulangiSandi: 'rahasia1',
      );
      auth.masuk('seva', 'rahasia1');

      await tester.pumpWidget(_bungkus(anak: const Kerangka(), auth: auth));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mulai rakit'));
      await tester.pumpAndSettle();

      expect(auth.sudahMasuk, isTrue);
      expect(find.text('PSU'), findsNothing);
      expect(find.byType(PenyusunScreen), findsWidgets);
    });
  });
}

List<ComponentType> p0(ComponentRepository r) => BuildConfig.stepCasingFirst;
