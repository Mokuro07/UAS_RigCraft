import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rigcraft/data/component_repository.dart';
import 'package:rigcraft/models/pc_component.dart';
import 'package:rigcraft/providers/auth_provider.dart';
import 'package:rigcraft/providers/configurator_provider.dart';
import 'package:rigcraft/screens/admin/admin_bundle_builder_screen.dart';
import 'package:rigcraft/screens/admin/admin_form_komponen_screen.dart';
import 'package:rigcraft/screens/admin/admin_komponen_screen.dart';
import 'package:rigcraft/screens/admin/admin_ringkasan_screen.dart';
import 'package:rigcraft/theme/app_theme.dart';
import 'package:rigcraft/widgets/daftar_komponen.dart';
import 'package:rigcraft/widgets/visual.dart';

const _katalog = [
  PcComponent(
    type: ComponentType.cpu,
    id: 'cpu-a',
    nama: 'Prosesor A',
    harga: 3000000,
    socketType: 'AM5',
    coreCount: 6,
    baseTdpWatt: 65,
    peakTdpWatt: 105,
  ),
  PcComponent(
    type: ComponentType.motherboard,
    id: 'mb-a',
    nama: 'Motherboard A',
    harga: 2500000,
    socketType: 'AM5',
    formFactor: 'ATX',
    ramType: 'DDR5',
    pcieGenGpu: 4,
    pcieGenSsd: 4,
  ),
  PcComponent(
    type: ComponentType.casing,
    id: 'cs-a',
    nama: 'Casing A',
    harga: 900000,
    supportedFormFactors: 'ATX,Micro-ATX,Mini-ITX',
    maxGpuLengthMm: 380,
    maxCoolerHeightMm: 170,
  ),
];

Widget _bungkus(Widget anak, {ComponentRepository? repo}) {
  final r =
      repo ?? ComponentRepository(awal: _katalog, pakaiPenyimpanan: false);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider<ComponentRepository>.value(value: r),
      ChangeNotifierProvider(
        create: (_) => ConfiguratorProvider(repository: r),
      ),
    ],
    child: MaterialApp(theme: bangunTema(), home: anak),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> layarTinggi(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('Judul bagian', () {
    testWidgets('tanpa garis panjang di kanan', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: bangunTema(),
          home: const Scaffold(body: JudulBagian('Terbaru')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('TERBARU'), findsOneWidget);
      expect(find.byType(Divider), findsNothing);
    });
  });

  group('Kartu statistik', () {
    testWidgets('teksnya rata tengah, bukan kiri ke kanan', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: bangunTema(),
          home: const Scaffold(
            body: SizedBox(
              width: 300,
              child: KartuStatistik(
                label: 'Komponen',
                nilai: '173',
                keterangan: 'Delapan kategori',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final judul = tester.widget<Text>(find.text('KOMPONEN'));
      final nilai = tester.widget<Text>(find.text('173'));
      final ket = tester.widget<Text>(find.text('Delapan kategori'));
      expect(judul.textAlign, TextAlign.center);
      expect(nilai.textAlign, TextAlign.center);
      expect(ket.textAlign, TextAlign.center);
    });
  });

  group('Sebaran kategori', () {
    testWidgets('berupa kartu yang bisa diketuk', (tester) async {
      await layarTinggi(tester);
      await tester.pumpWidget(_bungkus(const AdminRingkasanScreen()));
      await tester.pumpAndSettle();

      expect(find.text('SEBARAN KATEGORI'), findsOneWidget);
      // Baris titik-titik sudah tidak dipakai lagi.
      expect(find.byType(BarisTitik), findsNothing);
      expect(find.text('Prosesor'), findsWidgets);
    });

    testWidgets('kartu membuka daftar komponen jenis itu', (tester) async {
      await layarTinggi(tester);
      await tester.pumpWidget(_bungkus(const AdminRingkasanScreen()));
      await tester.pumpAndSettle();

      // Kartu sebaran ada di dalam Wrap; label "Prosesor" juga muncul di daftar
      // Terbaru, jadi pencarian dibatasi ke Wrap.
      await tester.tap(
        find
            .descendant(of: find.byType(Wrap), matching: find.text('Prosesor'))
            .first,
      );
      await tester.pumpAndSettle();

      final layar = tester.widget<AdminKomponenScreen>(
        find.byType(AdminKomponenScreen),
      );
      expect(layar.tipeAwal, ComponentType.cpu);
    });
  });

  group('Formulir komponen admin', () {
    testWidgets('kartu grafis punya isian generasi PCIe dan kelas performa', (
      tester,
    ) async {
      await layarTinggi(tester);
      await tester.pumpWidget(
        _bungkus(const AdminFormKomponenScreen(tipeAwal: ComponentType.gpu)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Generasi PCIe'), findsOneWidget);
      expect(find.text('Kelas performa (1-10)'), findsOneWidget);
    });

    testWidgets('motherboard punya dua jalur PCIe terpisah', (tester) async {
      await layarTinggi(tester);
      await tester.pumpWidget(
        _bungkus(
          const AdminFormKomponenScreen(tipeAwal: ComponentType.motherboard),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PCIe jalur kartu grafis'), findsOneWidget);
      expect(find.text('PCIe slot M.2'), findsOneWidget);
    });

    testWidgets('ada bagian foto produk dan spesifikasi lengkap', (
      tester,
    ) async {
      await layarTinggi(tester);
      await tester.pumpWidget(
        _bungkus(const AdminFormKomponenScreen(tipeAwal: ComponentType.cpu)),
      );
      await tester.pumpAndSettle();

      expect(find.text('FOTO PRODUK'), findsOneWidget);
      expect(find.text('Alamat foto'), findsOneWidget);
      expect(find.text('SPESIFIKASI LENGKAP'), findsOneWidget);
      // Saran label khas prosesor tersedia untuk ditambahkan cepat.
      expect(find.text('Cache L3 (MB)'), findsOneWidget);
    });

    testWidgets('menambah baris spesifikasi menambah isian', (tester) async {
      await layarTinggi(tester);
      await tester.pumpWidget(
        _bungkus(const AdminFormKomponenScreen(tipeAwal: ComponentType.cpu)),
      );
      await tester.pumpAndSettle();

      final sebelum = find.widgetWithText(TextField, 'Label').evaluate().length;
      await tester.tap(find.text('Cache L3 (MB)'));
      await tester.pumpAndSettle();
      final sesudah = find.widgetWithText(TextField, 'Label').evaluate().length;

      expect(sesudah, sebelum + 1);
    });

    testWidgets('pemilih jenis komponen bisa digeser', (tester) async {
      await layarTinggi(tester);
      await tester.pumpWidget(_bungkus(const AdminFormKomponenScreen()));
      await tester.pumpAndSettle();

      final geser = find.byWidgetPredicate(
        (w) =>
            w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
      );
      expect(geser, findsOneWidget);
    });
  });

  group('Bilah saring', () {
    testWidgets('hanya dua baris chip, bukan tiga', (tester) async {
      await layarTinggi(tester);
      final repo = ComponentRepository(awal: _katalog, pakaiPenyimpanan: false);
      await tester.pumpWidget(
        _bungkus(
          Scaffold(
            body: Consumer<ConfiguratorProvider>(
              builder: (ctx, prov, _) => DaftarKomponen(
                tipe: ComponentType.motherboard,
                modeJelajah: true,
              ),
            ),
          ),
          repo: repo,
        ),
      );
      await tester.pumpAndSettle();

      // Tepat dua baris chip mendatar: merek+ukuran, lalu urutan.
      final baris = find.byWidgetPredicate(
        (w) => w is ListView && w.scrollDirection == Axis.horizontal,
      );
      // Katalog uji hanya punya satu merek dan satu ukuran, jadi baris pertama
      // memang tidak muncul. Yang dijaga: jumlahnya tidak pernah lebih dari dua.
      expect(baris.evaluate().length, lessThanOrEqualTo(2));

      // Isi kedua baris tetap lengkap.
      expect(find.text('Harga terendah'), findsOneWidget);
      expect(find.text('Harga tertinggi'), findsOneWidget);
    });
  });

  group('Bilah saring pada katalog asli', () {
    testWidgets('casing menghasilkan tepat dua baris chip', (tester) async {
      await layarTinggi(tester);
      final mentah = File('assets/data/catalog.json').readAsStringSync();
      final data = jsonDecode(mentah) as Map<String, dynamic>;
      final semua = (data['komponen'] as List)
          .map((k) => PcComponent.fromJson(k as Map<String, dynamic>))
          .toList();
      final repo = ComponentRepository(awal: semua, pakaiPenyimpanan: false);

      await tester.pumpWidget(
        _bungkus(
          Scaffold(
            body: Consumer<ConfiguratorProvider>(
              builder: (ctx, prov, _) =>
                  DaftarKomponen(tipe: ComponentType.casing, modeJelajah: true),
            ),
          ),
          repo: repo,
        ),
      );
      await tester.pumpAndSettle();

      final baris = find.byWidgetPredicate(
        (w) => w is ListView && w.scrollDirection == Axis.horizontal,
      );
      // Casing punya banyak merek dan tiga ukuran, jadi kedua baris pasti ada.
      expect(baris.evaluate().length, 2);
    });
  });

  group('Penyusun bundle admin', () {
    testWidgets('mulai dari casing dan menampilkan satu langkah saja', (
      tester,
    ) async {
      await layarTinggi(tester);
      await tester.pumpWidget(_bungkus(const AdminBundleBuilderScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Casing'), findsOneWidget);
      expect(find.text('0 dari 8'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Lanjut'), findsOneWidget);
    });

    testWidgets('mengetuk komponen tidak memindahkan langkah', (tester) async {
      await layarTinggi(tester);
      await tester.pumpWidget(_bungkus(const AdminBundleBuilderScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Casing A'));
      await tester.pumpAndSettle();

      // Tetap di langkah casing, hanya jumlah terisi yang berubah.
      expect(find.text('Pilih Casing'), findsOneWidget);
      expect(find.text('1 dari 8'), findsOneWidget);
    });

    testWidgets('mengetuk ulang membatalkan pilihan', (tester) async {
      await layarTinggi(tester);
      await tester.pumpWidget(_bungkus(const AdminBundleBuilderScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Casing A'));
      await tester.pumpAndSettle();
      expect(find.text('1 dari 8'), findsOneWidget);

      await tester.tap(find.text('Casing A'));
      await tester.pumpAndSettle();
      expect(find.text('0 dari 8'), findsOneWidget);
    });

    testWidgets('tombol Kembali tidak terlipat dua baris', (tester) async {
      await layarTinggi(tester);
      await tester.pumpWidget(_bungkus(const AdminBundleBuilderScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
      await tester.pumpAndSettle();

      final t = tester.widget<Text>(find.text('Kembali'));
      expect(t.maxLines, 1);
      expect(t.softWrap, isFalse);
      // Tinggi tombol tetap satu baris, bukan dua.
      final kotak = tester.getSize(
        find.widgetWithText(OutlinedButton, 'Kembali'),
      );
      expect(kotak.height, lessThan(56));
    });

    testWidgets('Lanjut berpindah ke langkah berikutnya', (tester) async {
      await layarTinggi(tester);
      await tester.pumpWidget(_bungkus(const AdminBundleBuilderScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Lanjut'));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Prosesor'), findsOneWidget);
    });

    testWidgets('langkah terakhir menawarkan halaman identitas', (
      tester,
    ) async {
      await layarTinggi(tester);
      await tester.pumpWidget(_bungkus(const AdminBundleBuilderScreen()));
      await tester.pumpAndSettle();

      // Lewati tujuh langkah pertama.
      for (var i = 0; i < 7; i++) {
        await tester.tap(find.widgetWithText(OutlinedButton, 'Lewati'));
        await tester.pumpAndSettle();
      }

      expect(find.text('Pilih PSU'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Ringkasan'), findsOneWidget);
      // Panel daya muncul di langkah PSU, sama seperti alur pengguna.
      expect(find.text('PERKIRAAN DAYA SISTEM'), findsOneWidget);
    });

    testWidgets('halaman identitas muncul setelah menekan tombol terakhir', (
      tester,
    ) async {
      await layarTinggi(tester);
      await tester.pumpWidget(_bungkus(const AdminBundleBuilderScreen()));
      await tester.pumpAndSettle();

      for (var i = 0; i < 7; i++) {
        await tester.tap(find.widgetWithText(OutlinedButton, 'Lewati'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.widgetWithText(FilledButton, 'Ringkasan'));
      await tester.pumpAndSettle();

      expect(find.byType(AdminBundleIdentitasScreen), findsOneWidget);
      expect(find.text('IDENTITAS BUNDLE'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Simpan bundle'),
        findsOneWidget,
      );
    });
  });
}
