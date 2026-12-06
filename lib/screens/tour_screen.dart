import 'package:flutter/material.dart';

import '../preferencias.dart';
import '../theme.dart';
import '../widgets/comunes.dart';

/// Tutorial corto de 3 pantallas que se muestra la primera vez.
class TourScreen extends StatefulWidget {
  const TourScreen({super.key});

  @override
  State<TourScreen> createState() => _TourScreenState();
}

class _TourScreenState extends State<TourScreen> {
  final _paginas = PageController();
  int _actual = 0;

  static const _contenido = [
    (
      Icons.account_balance_wallet_outlined,
      'Define tu presupuesto',
      'Dinos con cuánto dinero cuentas esta semana y te decimos cuánto puedes gastar cada día. El semáforo te avisa si vas bien.',
    ),
    (
      Icons.add_circle_outline,
      'Anota en segundos',
      'Toca + para registrar un gasto. Guarda los que repites (como el camión o el café) para anotarlos con un solo toque.',
    ),
    (
      Icons.emoji_events_outlined,
      'Mantén tu racha',
      'Registra tus gastos cada día, desbloquea logros y el domingo revisa tu semana en resumen.',
    ),
  ];

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  void _terminar() {
    preferencias.marcarTourVisto();
    Navigator.of(context).pop();
  }

  void _siguiente() {
    if (_actual == _contenido.length - 1) {
      _terminar();
      return;
    }
    _paginas.nextPage(
        duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final ultima = _actual == _contenido.length - 1;
    return Theme(
      data: temaClaro,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: degradadoAzul),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _terminar,
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.white.withOpacity(0.9)),
                      child: const Text('Saltar'),
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _paginas,
                      onPageChanged: (i) => setState(() => _actual = i),
                      children: [
                        for (final (icono, titulo, texto) in _contenido)
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Icon(icono,
                                    size: 64, color: Paleta.azulOscuro),
                              ),
                              const SizedBox(height: 32),
                              Text(
                                titulo,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                texto,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 16,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _contenido.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _actual ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.white
                                .withOpacity(i == _actual ? 1 : 0.45),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  BotonBlanco(
                    texto: ultima ? '¡Empezar!' : 'Siguiente',
                    onPressed: _siguiente,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
