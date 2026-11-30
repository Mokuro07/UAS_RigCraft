import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rigcraft/data/component_repository.dart';
import 'package:rigcraft/data/field_spec.dart';
import 'package:rigcraft/models/constraint_result.dart';
import 'package:rigcraft/models/pc_component.dart';
import 'package:rigcraft/providers/auth_provider.dart';
import 'package:rigcraft/providers/configurator_provider.dart';
import 'package:rigcraft/models/bundle.dart';
import 'package:rigcraft/screens/admin/admin_form_komponen_screen.dart';
import 'package:rigcraft/screens/admin/admin_komponen_screen.dart';
import 'package:rigcraft/screens/kerangka.dart';
import 'package:rigcraft/theme/app_theme.dart';
import 'package:rigcraft/widgets/floating_nav_bar.dart';
import 'package:rigcraft/widgets/visual.dart';

/// Katalog kecil yang pasti, supaya pengujian tidak bergantung berkas aset.
List<PcComponent> katalogUji() => const [
  PcComponent(
    type: ComponentType.cpu,
    id: 'cpu-a',
    nama: 'Ryzen 5 7600',
    harga: 3000000,
    socketType: 'AM5',
    coreCount: 6,
    baseTdpWatt: 65,
    peakTdpWatt: 88,
    ramType: 'DDR5',
    maxRamSpeed: 5200,
  ),
  PcComponent(
    type: ComponentType.cpu,
    id: 'cpu-b',
    nama: 'Core i5-13400F',
    harga: 2800000,
    socketType: 'LGA1700',
    coreCount: 10,
    baseTdpWatt: 65,
    peakTdpWatt: 148,
    ramType: 'DDR4',
    maxRamSpeed: 3200,
  ),
  PcComponent(
    type: ComponentType.motherboard,
    id: 'mb-a',
    nama: 'B650M Pro',
    harga: 1900000,
    socketType: 'AM5',
    formFactor: 'mATX',
    ramType: 'DDR5',
    ramSlots: 4,
    maxRamSpeed: 6400,
  ),
  PcComponent(
    type: ComponentType.casing,
    id: 'case-a',
    nama: 'H5 Flow',
    harga: 1200000,
    supportedFormFactors: 'ATX,mATX,ITX',
    maxGpuLengthMm: 365,
    maxCoolerHeightMm: 165,
    supportedRadiator: '120,240',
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

  group('Kartu komponen', () {
    testWidgets('menampilkan nama, harga, dan status', (tester) async {
      final k = katalogUji().first;
      await tester.pumpWidget(
        bungkus(
          anak: Scaffold(
            body: KartuKomponen(
              komponen: k,
              status: const ConstraintResult(CompatStatus.kompatibel),
              terpilih: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Ryzen 5 7600'), findsOneWidget);
      expect(find.text('Cocok'), findsOneWidget);
      expect(find.textContaining('Rp'), findsWidgets);
    });

    testWidgets('komponen terpilih memakai ikon terpilih', (tester) async {
      final k = katalogUji().first;
      await tester.pumpWidget(
        bungkus(
          anak: Scaffold(
            body: KartuKomponen(
              komponen: k,
              status: const ConstraintResult(CompatStatus.terpilih),
              terpilih: true,
              onTap: () {},
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.radio_button_checked), findsWidgets);
      expect(find.text('Dipilih'), findsOneWidget);
    });
  });

  group('Layar masuk', () {
    testWidgets('sandi salah menampilkan pesan galat', (tester) async {
      await tester.pumpWidget(bungkus(anak: const Kerangka()));

      await tester.enterText(find.byType(TextFormField).at(0), 'user');
      await tester.enterText(find.byType(TextFormField).at(1), 'salah');
      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Nama pengguna atau kata sandi salah.'), findsWidgets);
    });

    testWidgets('akun hasil daftar bisa masuk dan membuka beranda', (
      tester,
    ) async {
      final auth = AuthProvider();
      final galat = await auth.daftar(
        nama: 'Seva',
        pengguna: 'seva',
        sandi: 'rahasia1',
        ulangiSandi: 'rahasia1',
      );
      expect(galat, isNull, reason: 'pendaftaran harus berhasil');

      await tester.pumpWidget(bungkus(anak: const Kerangka(), auth: auth));

      await tester.enterText(find.byType(TextFormField).at(0), 'seva');
      await tester.enterText(find.byType(TextFormField).at(1), 'rahasia1');
      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('Beranda'), findsOneWidget);
      // Nav melayang hanya memberi label pada tab aktif; daftar tab diperiksa
      // dari data nav-nya.
      final nav = tester.widget<FloatingNavBar>(find.byType(FloatingNavBar));
      expect(nav.item.map((e) => e.label), [
        'Beranda',
        'Rakit',
        'Siap Pakai',
        'Profil',
      ]);
    });

    testWidgets('layar masuk tidak menampilkan kredensial apa pun', (
      tester,
    ) async {
      await tester.pumpWidget(bungkus(anak: const Kerangka()));
      expect(find.text('AKUN CONTOH'), findsNothing);
      expect(find.textContaining('user123'), findsNothing);
      expect(find.textContaining('admin123'), findsNothing);
    });

    testWidgets('masuk sebagai admin membuka dasbor admin', (tester) async {
      await tester.pumpWidget(bungkus(anak: const Kerangka()));

      await tester.enterText(find.byType(TextFormField).at(0), 'admin');
      await tester.enterText(find.byType(TextFormField).at(1), 'admin123');
      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pumpAndSettle();

      expect(find.text('ADMIN'), findsOneWidget);
      final nav = tester.widget<FloatingNavBar>(find.byType(FloatingNavBar));
      expect(
        nav.item.map((e) => e.label),
        containsAll(['Ringkasan', 'Komponen', 'Bundle', 'Profil']),
      );
    });

    testWidgets('avatar di beranda membuka tab Profil', (tester) async {
      final auth = AuthProvider()..masukTamu();
      await tester.pumpWidget(bungkus(anak: const Kerangka(), auth: auth));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('avatar-profil')));
      await tester.pumpAndSettle();

      final nav = tester.widget<FloatingNavBar>(find.byType(FloatingNavBar));
      expect(
        nav.indeks,
        nav.item.indexWhere((e) => e.label == 'Profil'),
        reason: 'mengetuk avatar harus pindah ke tab Profil',
      );
    });

    testWidgets('tamu tidak melihat menu admin', (tester) async {
      final auth = AuthProvider()..masukTamu();
      await tester.pumpWidget(bungkus(anak: const Kerangka(), auth: auth));
      await tester.pumpAndSettle();

      // Guest hanya mendapat dua tab: Beranda dan Profil.
      expect(find.text('Beranda'), findsOneWidget);
      final nav = tester.widget<FloatingNavBar>(find.byType(FloatingNavBar));
      expect(nav.item.map((e) => e.label), ['Beranda', 'Profil']);
      expect(find.text('Ringkasan'), findsNothing);
    });
  });

  group('Formulir komponen', () {
    test('validasi menolak kolom wajib yang kosong', () {
      final galat = validasiIsian(ComponentType.cpu, {'nama': 'Uji'});
      expect(galat.containsKey('nama'), isFalse);
      expect(galat.containsKey('harga'), isTrue);
      expect(galat.containsKey('socketType'), isTrue);
      expect(galat.containsKey('peakTdpWatt'), isTrue);
    });

    test('validasi menolak angka nol dan bukan angka', () {
      final galat = validasiIsian(ComponentType.gpu, {
        'nama': 'RTX Uji',
        'harga': '0',
        'vramGb': 'abc',
        'tdpWatt': '150',
        'lengthMm': '240',
      });
      expect(galat['harga'], isNotNull);
      expect(galat['vramGb'], isNotNull);
      expect(galat.containsKey('tdpWatt'), isFalse);
      expect(galat.containsKey('lengthMm'), isFalse);
    });

    test('bangunKomponen mengubah teks menjadi angka', () {
      final k = bangunKomponen(
        tipe: ComponentType.gpu,
        id: 'gpu-baru-1',
        nilai: {
          'nama': 'RTX 4060',
          'harga': '4500000',
          'vramGb': '8',
          'tdpWatt': '115',
          'lengthMm': '244',
        },
      );
      expect(k.type, ComponentType.gpu);
      expect(k.harga, 4500000);
      expect(k.vramGb, 8);
      expect(k.lengthMm, 244);
      expect(k.socketType, isNull);
    });
  });

  group('Admin komponen', () {
    testWidgets('daftar menampilkan komponen katalog', (tester) async {
      await tester.pumpWidget(bungkus(anak: const AdminKomponenScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Ryzen 5 7600'), findsOneWidget);
      expect(find.text('Core i5-13400F'), findsOneWidget);
      expect(find.text('4 komponen'), findsOneWidget);
    });

    testWidgets('hapus komponen menghilangkannya dari daftar', (tester) async {
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      await tester.pumpWidget(
        bungkus(anak: const AdminKomponenScreen(), repo: repo),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Hapus Ryzen 5 7600'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus komponen?'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
      await tester.pumpAndSettle();

      expect(repo.byId('cpu-a'), isNull);
      expect(find.text('Ryzen 5 7600'), findsNothing);
      expect(find.text('3 komponen'), findsOneWidget);
    });
  });

  group('Repositori', () {
    test('tambah, ubah, dan hapus komponen', () async {
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      const baru = PcComponent(
        type: ComponentType.psu,
        id: 'psu-a',
        nama: 'RM650x',
        harga: 1100000,
        wattage: 650,
        efficiency: '80+ Gold',
        psuFormFactor: 'ATX',
      );
      expect(await repo.tambahKomponen(baru), isTrue);
      expect(
        await repo.tambahKomponen(baru),
        isFalse,
        reason: 'id ganda ditolak',
      );
      expect(repo.byType(ComponentType.psu).length, 1);

      await repo.ubahKomponen(baru.copyWith(harga: 999000));
      expect(repo.byId('psu-a')!.harga, 999000);

      await repo.hapusKomponen('psu-a');
      expect(repo.byId('psu-a'), isNull);
    });

    test('id baru tidak bentrok', () {
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      expect(repo.idBaru(ComponentType.gpu), 'gpu-baru-1');
    });
  });

  group('Admin tambah komponen lewat formulir', () {
    /// Layar uji dibuat tinggi supaya seluruh field di dalam ListView terbangun.
    Future<void> siapkan(WidgetTester tester) async {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    testWidgets('isian lengkap menyimpan komponen baru', (tester) async {
      await siapkan(tester);
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      await tester.pumpWidget(
        bungkus(
          anak: const AdminFormKomponenScreen(tipeAwal: ComponentType.cooler),
          repo: repo,
        ),
      );
      await tester.pumpAndSettle();

      // Urutan isian: nama, harga, lalu kolom teknis pendingin.
      final teks = find.byType(TextFormField);
      await tester.enterText(teks.at(0), 'DeepCool AK400 Uji');
      await tester.enterText(teks.at(1), '650000');
      await tester.enterText(teks.at(2), '220');
      await tester.enterText(teks.at(3), '155');
      await tester.pumpAndSettle();

      // Dropdown pertama adalah jenis pendingin.
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Udara').last);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Simpan'));
      await tester.pumpAndSettle();

      final baru = repo.semua.where((c) => c.nama == 'DeepCool AK400 Uji');
      expect(baru.length, 1);
      expect(baru.first.type, ComponentType.cooler);
      expect(baru.first.harga, 650000);
      expect(baru.first.maxTdpWatt, 220);
      expect(baru.first.heightMm, 155);
      expect(baru.first.pendinginUdara, isTrue);
    });

    testWidgets('isian wajib kosong menolak simpan', (tester) async {
      await siapkan(tester);
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      final sebelum = repo.semua.length;
      await tester.pumpWidget(
        bungkus(anak: const AdminFormKomponenScreen(), repo: repo),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Simpan'));
      await tester.pumpAndSettle();

      expect(repo.semua.length, sebelum, reason: 'tidak boleh tersimpan');
      expect(find.textContaining('wajib diisi'), findsWidgets);
    });
  });

  group('Bundle', () {
    test('tambah, ubah, hapus bundle', () async {
      final repo = ComponentRepository(
        awal: katalogUji(),
        pakaiPenyimpanan: false,
      );
      const b = Bundle(
        id: 'bundle-1',
        nama: 'Uji Bundle',
        deskripsi: 'Untuk pengujian',
        kategori: 'Uji',
        komponenIds: ['cpu-a', 'mb-a', 'case-a'],
      );
      expect(await repo.tambahBundle(b), isTrue);
      expect(repo.bundles.length, 1);
      expect(b.totalHarga(repo.semua), 6100000);
      expect(b.idHilang(repo.semua), isEmpty);

      await repo.ubahBundle(b.copyWith(nama: 'Uji Bundle Baru'));
      expect(repo.bundleById('bundle-1')!.nama, 'Uji Bundle Baru');

      await repo.hapusKomponen('cpu-a');
      expect(repo.bundleById('bundle-1')!.idHilang(repo.semua), ['cpu-a']);

      await repo.hapusBundle('bundle-1');
      expect(repo.bundles, isEmpty);
    });
  });
}
