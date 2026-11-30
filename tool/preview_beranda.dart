// Pratinjau layar tanpa melewati layar masuk — hanya untuk pengembangan.
//
// Bukan bagian aplikasi. Jalankan:
//   flutter run -d chrome -t tool/preview_beranda.dart
// Semua provider, katalog, dan layar asli dipakai; hanya sesi login diisi
// otomatis supaya halaman bisa ditinjau cepat.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:rigcraft/data/component_repository.dart';
import 'package:rigcraft/providers/auth_provider.dart';
import 'package:rigcraft/providers/configurator_provider.dart';
import 'package:rigcraft/providers/theme_provider.dart';
import 'package:rigcraft/screens/kerangka.dart';
import 'package:rigcraft/screens/penyusun_screen.dart';
import 'package:rigcraft/theme/app_fonts.dart';
import 'package:rigcraft/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppFonts.muat();
  runApp(const Pratinjau());
}

class Pratinjau extends StatefulWidget {
  const Pratinjau({super.key});

  @override
  State<Pratinjau> createState() => _PratinjauState();
}

class _PratinjauState extends State<Pratinjau> {
  final _repo = ComponentRepository();
  final _auth = AuthProvider();
  final _tema = TemaProvider();
  late final _prov = ConfiguratorProvider(repository: _repo);
  bool _siap = false;

  @override
  void initState() {
    super.initState();
    _siapkan();
  }

  Future<void> _siapkan() async {
    await _repo.muat();
    await _auth.daftar(
      nama: 'Sigit Permana',
      pengguna: 'sigit',
      sandi: 'rahasia1',
      ulangiSandi: 'rahasia1',
    );
    // ?login=1 menampilkan layar masuk (tanpa sesi).
    if (Uri.base.queryParameters['login'] != '1') {
      _auth.masuk('sigit', 'rahasia1');
    }
    // Isi rakitan contoh dengan urutan langkah asli supaya lolos pemeriksaan.
    for (final t in _prov.langkahAktif) {
      for (final k in _repo.byType(t)) {
        if (_prov.status(k).bolehDipilih) {
          _prov.pilih(k);
          break;
        }
      }
    }
    _prov.keLangkah(0);
    // ?dark=1 memaksa mode gelap untuk pratinjau.
    if (Uri.base.queryParameters['dark'] == '1') {
      await _tema.atur(true);
    }
    if (mounted) setState(() => _siap = true);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<TemaProvider>.value(value: _tema),
        ChangeNotifierProvider<AuthProvider>.value(value: _auth),
        ChangeNotifierProvider<ComponentRepository>.value(value: _repo),
        ChangeNotifierProvider<ConfiguratorProvider>.value(value: _prov),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: bangunTemaTerang(),
        darkTheme: bangunTemaGelap(),
        themeMode: _tema.mode,
        home: _siap
            ? _layar(Uri.base.queryParameters['tab'])
            : const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
    );
  }

  /// tab=0..3 pilih tab nav · tab=-1 langsung layar Rakit · kosong = Beranda.
  Widget _layar(String? tab) {
    final n = int.tryParse(tab ?? '') ?? 0;
    if (n < 0) return const PenyusunScreen();
    return Kerangka(tabAwal: n);
  }
}
