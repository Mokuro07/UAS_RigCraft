import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/floating_nav_bar.dart';
import 'admin/admin_bundle_screen.dart';
import 'admin/admin_komponen_screen.dart';
import 'admin/admin_ringkasan_screen.dart';
import 'beranda_screen.dart';
import 'bundle_screen.dart';
import 'masuk_screen.dart';
import 'profil_screen.dart';
import 'penyusun_screen.dart';

/// Kerangka utama: memilih layar masuk atau kerangka navigasi sesuai peran.
class Kerangka extends StatelessWidget {
  const Kerangka({super.key, this.tabAwal = 0});

  /// Tab yang dibuka pertama kali. Dipakai pratinjau/tautan langsung.
  final int tabAwal;

  @override
  Widget build(BuildContext context) {
    final sudahMasuk = context.select<AuthProvider, bool>((a) => a.sudahMasuk);
    if (!sudahMasuk) return const MasukScreen();
    return _NavShell(tabAwal: tabAwal);
  }
}

/// Jalan pintas antar-tab dari dalam layar mana pun (mis. ketuk avatar di
/// Beranda untuk membuka Profil).
class NavScope extends InheritedWidget {
  const NavScope({super.key, required this.buka, required super.child});

  /// Membuka tab berdasarkan label nav ("Profil", "Rakit", ...).
  final void Function(String label) buka;

  static NavScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NavScope>();

  @override
  bool updateShouldNotify(NavScope oldWidget) => false;
}

class _Item {
  const _Item(this.label, this.ikon, this.ikonAktif, this.bangun);
  final String label;
  final IconData ikon;
  final IconData ikonAktif;
  final Widget Function() bangun;
}

class _NavShell extends StatefulWidget {
  const _NavShell({this.tabAwal = 0});

  final int tabAwal;

  @override
  State<_NavShell> createState() => _NavShellState();
}

class _NavShellState extends State<_NavShell> {
  late int _indeks = widget.tabAwal;

  @override
  Widget build(BuildContext context) {
    final admin = context.select<AuthProvider, bool>((a) => a.admin);
    final tamu = context.select<AuthProvider, bool>((a) => a.tamu);
    final item = admin
        ? <_Item>[
            _Item(
              'Ringkasan',
              Icons.dashboard_outlined,
              Icons.dashboard,
              () => const AdminRingkasanScreen(),
            ),
            _Item(
              'Komponen',
              Icons.memory_outlined,
              Icons.memory,
              () => const AdminKomponenScreen(),
            ),
            _Item(
              'Bundle',
              Icons.layers_outlined,
              Icons.layers,
              () => const AdminBundleScreen(),
            ),
            _Item(
              'Profil',
              Icons.person_outline,
              Icons.person,
              () => const ProfilScreen(),
            ),
          ]
        : tamu
        ? <_Item>[
            _Item(
              'Beranda',
              Icons.home_outlined,
              Icons.home,
              () => const BerandaScreen(),
            ),
            _Item(
              'Profil',
              Icons.person_outline,
              Icons.person,
              () => const ProfilScreen(),
            ),
          ]
        : <_Item>[
            _Item(
              'Beranda',
              Icons.home_outlined,
              Icons.home,
              () => const BerandaScreen(),
            ),
            _Item(
              'Rakit',
              Icons.tune,
              Icons.tune,
              () => const PenyusunScreen(),
            ),
            _Item(
              'Siap Pakai',
              Icons.inventory_2_outlined,
              Icons.inventory_2,
              () => const BundleScreen(),
            ),
            _Item(
              'Profil',
              Icons.person_outline,
              Icons.person,
              () => const ProfilScreen(),
            ),
          ];

    // Peran berganti (mis. keluar lalu masuk sebagai admin): kembalikan ke tab
    // pertama supaya indeks tidak menunjuk layar yang salah.
    if (_indeks >= item.length) _indeks = 0;

    final isi = Scaffold(
      body: IndexedStack(
        index: _indeks,
        children: [for (final i in item) i.bangun()],
      ),
      bottomNavigationBar: FloatingNavBar(
        indeks: _indeks,
        onPilih: (i) => setState(() => _indeks = i),
        item: [
          for (final i in item)
            NavItemData(label: i.label, ikon: i.ikon, ikonAktif: i.ikonAktif),
        ],
      ),
    );

    return NavScope(
      buka: (label) {
        final i = item.indexWhere((e) => e.label == label);
        if (i >= 0 && i != _indeks) setState(() => _indeks = i);
      },
      child: isi,
    );
  }
}
