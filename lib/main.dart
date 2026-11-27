import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/component_repository.dart';
import 'providers/auth_provider.dart';
import 'providers/configurator_provider.dart';
import 'screens/kerangka.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RigCraftApp());
}

class RigCraftApp extends StatelessWidget {
  const RigCraftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..muat()),
        ChangeNotifierProvider(create: (_) => ComponentRepository()..muat()),
        ChangeNotifierProvider(
          create: (ctx) =>
              ConfiguratorProvider(repository: ctx.read<ComponentRepository>()),
        ),
      ],
      child: MaterialApp(
        title: 'RigCraft',
        debugShowCheckedModeBanner: false,
        theme: bangunTema(),
        home: const Kerangka(),
      ),
    );
  }
}
