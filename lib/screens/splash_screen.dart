import 'dart:async';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../services/nube.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1200), () async {
      // Si ya había una sesión abierta en Supabase, se cargan sus datos.
      if (Nube.haySesion && estado.usuario == null) {
        try {
          await estado.cargarDeNube();
        } catch (_) {
          // Sin internet o sin tablas: se muestra la bienvenida.
        }
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => estado.usuario == null
              ? const WelcomeScreen()
              : const HomeScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: degradadoAzul),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/puerquito_dorado.png',
                  width: 190,
                  height: 190,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 18),
                const Text(
                  'GASTA BIEN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 22),
                const CircularProgressIndicator(color: Colors.white),
              ],
            ),
          ),
        ),
      );
}
