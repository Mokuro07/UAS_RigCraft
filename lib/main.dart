import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/component_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/configurator_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/kerangka.dart';
import 'theme/app_fonts.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Muat keluarga huruf design system sekali di awal (Plus Jakarta Sans +
  // Inter). Tanpa ini, gaya const yang menunjuk nama keluarga akan jatuh ke
  // Roboto sampai huruf selesai diunduh.
  AppFonts.muat();
  runApp(const RigCraftApp());
}

class RigCraftApp extends StatelessWidget {
  const RigCraftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TemaProvider()..muat()),
        ChangeNotifierProvider(create: (_) => AuthProvider()..muat()),
        ChangeNotifierProvider(create: (_) => ComponentRepository()..muat()),
        ChangeNotifierProvider(
          create: (ctx) {
            final repo = ctx.read<ComponentRepository>();
            final auth = ctx.read<AuthProvider>();
            final prov = ConfiguratorProvider(repository: repo);
            // Rakitan disimpan per akun. Setiap kali akun berganti (masuk,
            // keluar, ganti pengguna), rakitan lama disimpan dan rakitan milik
            // akun baru dimuat.
            auth.addListener(() {
              if (auth.sudahMasuk) prov.gantiAkun(auth.pengguna);
            });
            Future.doWhile(() async {
              await Future<void>.delayed(const Duration(milliseconds: 40));
              return !repo.siap;
            }).then((_) => prov.pulihkanSesiTerakhir());
            return prov;
          },
        ),
      ],
      child: Consumer<TemaProvider>(
        builder: (ctx, tema, _) => MaterialApp(
          title: 'RigCraft',
          debugShowCheckedModeBanner: false,
          theme: bangunTemaTerang(),
          darkTheme: bangunTemaGelap(),
          themeMode: tema.mode,
          // Kunci berubah saat mode berganti supaya seluruh pohon widget
          // dibangun ulang; teks dengan gaya eksplisit tidak ikut InheritedWidget
          // tema, jadi tanpa ini warnanya bisa tertinggal mode lama.
          home: Kerangka(key: ValueKey(tema.gelap)),
        ),
      ),
    );
  }
}
