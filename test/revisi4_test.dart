import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rigcraft/data/component_repository.dart';
import 'package:rigcraft/models/build_config.dart';
import 'package:rigcraft/models/constraint_result.dart';
import 'package:rigcraft/models/pc_component.dart';
import 'package:rigcraft/providers/auth_provider.dart';
import 'package:rigcraft/providers/configurator_provider.dart';
import 'package:rigcraft/screens/profil_screen.dart';
import 'package:rigcraft/theme/app_theme.dart';
import 'package:rigcraft/widgets/visual.dart';

late List<PcComponent> katalog;

Widget _bungkus(Widget anak, {AuthProvider? auth, ConfiguratorProvider? prov}) {
  final repo = ComponentRepository(awal: katalog, pakaiPenyimpanan: false);
  final p = prov ?? ConfiguratorProvider(repository: repo);
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: auth ?? AuthProvider()),
      ChangeNotifierProvider<ComponentRepository>.value(value: repo),
      ChangeNotifierProvider<ConfiguratorProvider>.value(value: p),
    ],
    child: MaterialApp(theme: bangunTema(), home: anak),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  setUpAll(() {
    final mentah = File('assets/data/catalog.json').readAsStringSync();
    final data = jsonDecode(mentah) as Map<String, dynamic>;
    katalog = (data['komponen'] as List)
        .map((k) => PcComponent.fromJson(k as Map<String, dynamic>))
        .toList();
  });

  PcComponent cari(bool Function(PcComponent) syarat) =>
      katalog.firstWhere(syarat);

  ConfiguratorProvider provBaru() => ConfiguratorProvider(
    repository: ComponentRepository(awal: katalog, pakaiPenyimpanan: false),
  );

  group('Eliminasi casing pada Mode Kebutuhan', () {
    test('casing kecil diberi status tidak cocok bila motherboard ATX', () {
      final p = provBaru()..gantiMode(BuildMode.cpuFirst);
      final atx = cari(
        (k) =>
            k.type == ComponentType.motherboard &&
            k.formFactor == 'ATX' &&
            k.socketType == 'AM5',
      );
      final kecil = cari(
        (k) => k.type == ComponentType.casing && !k.formFactors.contains('ATX'),
      );

      p.pilih(atx);
      final s = p.status(kecil);

      expect(
        s.status,
        CompatStatus.tidakKompatibel,
        reason: 'kartu casing tidak boleh menulis Cocok',
      );
      expect(s.bolehDipilih, isFalse);
      expect(s.alasanUtama!.kode, 'R1');
    });

    test('casing besar tetap cocok untuk motherboard ATX', () {
      final p = provBaru()..gantiMode(BuildMode.cpuFirst);
      final atx = cari(
        (k) =>
            k.type == ComponentType.motherboard &&
            k.formFactor == 'ATX' &&
            k.socketType == 'AM5',
      );
      final besar = cari(
        (k) => k.type == ComponentType.casing && k.formFactors.contains('ATX'),
      );

      p.pilih(atx);
      expect(p.status(besar).status, isNot(CompatStatus.tidakKompatibel));
    });

    test('mengganti ke casing kecil melepas motherboard yang tidak muat', () {
      final p = provBaru()..gantiMode(BuildMode.cpuFirst);
      final atx = cari(
        (k) =>
            k.type == ComponentType.motherboard &&
            k.formFactor == 'ATX' &&
            k.socketType == 'AM5',
      );
      final kecil = cari(
        (k) => k.type == ComponentType.casing && !k.formFactors.contains('ATX'),
      );

      p.pilih(atx);
      expect(p.config.motherboard, isNotNull);

      p.pilih(kecil);

      expect(p.config.casing?.id, kecil.id, reason: 'casing tetap terpakai');
      expect(p.config.motherboard, isNull, reason: 'motherboard dilepas');
      expect(p.notifikasi, contains('direset'));
    });

    test('casing yang panjang kartunya kurang juga ditandai', () {
      final p = provBaru()..gantiMode(BuildMode.cpuFirst);
      final gpu = cari(
        (k) => k.type == ComponentType.gpu && (k.lengthMm ?? 0) > 300,
      );
      final sempit = cari(
        (k) =>
            k.type == ComponentType.casing &&
            (k.maxGpuLengthMm ?? 999) < (gpu.lengthMm ?? 0),
      );

      p.pilih(gpu);
      final s = p.status(sempit);
      expect(s.status, CompatStatus.tidakKompatibel);
      expect(s.alasanUtama!.kode, 'R2');
    });
  });

  group('Rentang anjuran PSU', () {
    test('menyajikan rentang, bukan satu angka', () {
      final p = provBaru();
      final cpu = cari((k) => k.type == ComponentType.cpu);
      final gpu = cari((k) => k.type == ComponentType.gpu);
      p.pilih(cpu);
      p.pilih(gpu);

      // dayaSistem = TDP cpu + TDP gpu + 80 dasar + 40 periferal
      final total = p.dayaSistem;
      final bawah = p.rekomendasiPsuSistem;
      final atas = int.parse(
        p.rentangPsuSistem.split('-').last.replaceAll(' W', ''),
      );

      expect(bawah, greaterThanOrEqualTo((total * 1.2).floor()));
      expect(atas, greaterThan(bawah));
      expect(p.rentangPsuSistem, matches(RegExp(r'^\d+-\d+ W$')));
    });

    test('kebutuhan 418 W menghasilkan rentang 550-800 W', () {
      final p = provBaru();
      // 298 W dari cpu+gpu supaya total persis 418 W.
      const cpu = PcComponent(
        type: ComponentType.cpu,
        id: 'x-cpu',
        nama: 'Uji',
        harga: 1,
        peakTdpWatt: 148,
      );
      const gpu = PcComponent(
        type: ComponentType.gpu,
        id: 'x-gpu',
        nama: 'Uji',
        harga: 1,
        tdpWatt: 150,
      );
      p.pilih(cpu);
      p.pilih(gpu);
      expect(p.dayaSistem, 418);
      expect(p.rentangPsuSistem, '550-800 W');
    });
  });

  group('Tampilan', () {
    testWidgets('judul bagian tanpa nomor', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: bangunTema(),
          home: const Scaffold(body: JudulBagian('Catatan')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('CATATAN'), findsOneWidget);
      expect(find.text('01'), findsNothing);
    });

    testWidgets('profil: baris rakitan tersimpan sudah dihapus', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final auth = AuthProvider()..masukTamu();
      await tester.pumpWidget(_bungkus(const ProfilScreen(), auth: auth));
      await tester.pumpAndSettle();

      // Pemilik proyek menilai baris ini tidak terpakai dan meminta dihapus.
      expect(find.text('Rakitan tersimpan'), findsNothing);
      expect(find.text('Komponen di katalog'), findsOneWidget);
    });

    testWidgets('profil: bundle membuka layar bundle', (tester) async {
      tester.view.physicalSize = const Size(900, 2200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final auth = AuthProvider()..masukTamu();
      await tester.pumpWidget(_bungkus(const ProfilScreen(), auth: auth));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bundle siap pakai'));
      await tester.pumpAndSettle();

      expect(find.text('Siap Pakai'), findsWidgets);
    });
  });
}
