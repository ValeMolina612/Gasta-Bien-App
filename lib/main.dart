import 'package:flutter/material.dart';

import 'preferencias.dart';
import 'screens/splash_screen.dart';
import 'services/notificaciones.dart';
import 'services/nube.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await preferencias.iniciar();
  await Nube.iniciar();
  await Notificaciones.instancia.iniciar();
  runApp(const GastaBienApp());
}

/// Aplicación raíz.
class GastaBienApp extends StatelessWidget {
  const GastaBienApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Se reconstruye solo cuando cambia el modo oscuro o el tamaño de letra.
    return ListenableBuilder(
      listenable: preferencias,
      builder: (context, _) => MaterialApp(
        title: 'Gasta Bien',
        debugShowCheckedModeBanner: false,
        theme: temaClaro,
        darkTheme: temaOscuro,
        themeMode: preferencias.modoOscuro ? ThemeMode.dark : ThemeMode.light,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: preferencias.letraGrande
                  ? const TextScaler.linear(1.15)
                  : media.textScaler,
            ),
            child: child!,
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
