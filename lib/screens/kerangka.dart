import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/design_tokens.dart';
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
  const Kerangka({super.key});

  @override
  Widget build(BuildContext context) {
    final sudahMasuk = context.select<AuthProvider, bool>((a) => a.sudahMasuk);
    if (!sudahMasuk) return const MasukScreen();
    return const _NavShell();
  }
}

class _Item {
  const _Item(this.label, this.ikon, this.ikonAktif, this.bangun);
  final String label;
  final IconData ikon;
  final IconData ikonAktif;
  final Widget Function() bangun;
}

class _NavShell extends StatefulWidget {
  const _NavShell();

  @override
  State<_NavShell> createState() => _NavShellState();
}

class _NavShellState extends State<_NavShell> {
  int _indeks = 0;

  @override
  Widget build(BuildContext context) {
    final admin = context.select<AuthProvider, bool>((a) => a.admin);
    final tamu = context.select<AuthProvider, bool>((a) => a.tamu);
    final item = admin
        ? <_Item>[
            _Item('Ringkasan', Icons.dashboard_outlined, Icons.dashboard,
                () => const AdminRingkasanScreen()),
            _Item('Komponen', Icons.memory_outlined, Icons.memory,
                () => const AdminKomponenScreen()),
            _Item('Bundle', Icons.layers_outlined, Icons.layers,
                () => const AdminBundleScreen()),
            _Item('Profil', Icons.person_outline, Icons.person,
                () => const ProfilScreen()),
          ]
        : tamu
            ? <_Item>[
                _Item('Beranda', Icons.home_outlined, Icons.home,
                    () => const BerandaScreen()),
                _Item('Profil', Icons.person_outline, Icons.person,
                    () => const ProfilScreen()),
              ]
            : <_Item>[
            _Item('Beranda', Icons.home_outlined, Icons.home,
                () => const BerandaScreen()),
            _Item('Rakit', Icons.tune, Icons.tune, () => const PenyusunScreen()),
            _Item('Siap Pakai', Icons.inventory_2_outlined, Icons.inventory_2,
                () => const BundleScreen()),
            _Item('Profil', Icons.person_outline, Icons.person,
                () => const ProfilScreen()),
          ];

    // Peran berganti (mis. keluar lalu masuk sebagai admin): kembalikan ke tab
    // pertama supaya indeks tidak menunjuk layar yang salah.
    if (_indeks >= item.length) _indeks = 0;

    return Scaffold(
      body: IndexedStack(
        index: _indeks,
        children: [for (final i in item) i.bangun()],
      ),
      bottomNavigationBar: _NavigasiBawah(
        item: item,
        indeks: _indeks,
        onPilih: (i) => setState(() => _indeks = i),
      ),
    );
  }
}

class _NavigasiBawah extends StatelessWidget {
  const _NavigasiBawah({
    required this.item,
    required this.indeks,
    required this.onPilih,
  });

  final List<_Item> item;
  final int indeks;
  final ValueChanged<int> onPilih;

  @override
  Widget build(BuildContext context) {
    final bawah = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: const BoxDecoration(
        color: RgColors.surface,
        border: Border(top: BorderSide(color: RgColors.border)),
      ),
      padding: EdgeInsets.only(bottom: bawah),
      child: SizedBox(
        height: RgSize.navBar,
        child: Row(
          children: [
            for (var i = 0; i < item.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == indeks,
                  button: true,
                  label: item[i].label,
                  child: InkWell(
                    onTap: () => onPilih(i),
                    highlightColor: RgColors.pressedNeutral,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 24,
                          height: 2,
                          margin: const EdgeInsets.only(bottom: 6),
                          color: i == indeks ? RgColors.accent : Colors.transparent,
                        ),
                        Icon(
                          i == indeks ? item[i].ikonAktif : item[i].ikon,
                          size: RgSize.iconLg,
                          color: i == indeks
                              ? RgColors.accent
                              : RgColors.textSecondary,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item[i].label,
                          style: RgType.micro.copyWith(
                            fontSize: 11,
                            color: i == indeks
                                ? RgColors.accent
                                : RgColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
