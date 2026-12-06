import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../preferencias.dart';
import '../theme.dart';
import '../widgets/comunes.dart';
import '../widgets/dialogo_presupuesto.dart';
import 'expenses_tab.dart';
import 'logros_screen.dart';
import 'management_screens.dart';

/// Resumen de la semana: presupuesto, gastado, disponible y categorías.
class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key});

  static const _maxGastosVisibles = 8;

  static const _colores = {
    Categoria.comida: Color(0xFFE08A3C),
    Categoria.transporte: Color(0xFF5B8FC9),
    Categoria.renta: Color(0xFF7A62C9),
    Categoria.escuela: Color(0xFF2E9E6B),
    Categoria.ocio: Color(0xFFD1578C),
    Categoria.otro: Color(0xFF8A94A6),
  };

  /// Colores para las categorías personalizadas.
  static const _coloresExtra = [
    Color(0xFF3BA7A0),
    Color(0xFFC9A227),
    Color(0xFF9C5BC9),
    Color(0xFFCF6B4E),
    Color(0xFF4E7FCF),
  ];

  static Color _colorDe(String nombre, int indice) {
    for (final e in _colores.entries) {
      if (e.key.nombre == nombre) return e.value;
    }
    return _coloresExtra[indice % _coloresExtra.length];
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final disponible = estado.disponible;
        final excedido = disponible < 0;
        final avance = estado.avancePresupuesto;
        final colorBarra = excedido
            ? Paleta.rojo
            : (avance > 0.8 ? Paleta.ambar : Paleta.verde);
        final porCategoria = estado.gastoPorCategoriaNombre;
        final categoriasOrdenadas = porCategoria.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final coloresCategorias = [
          for (var i = 0; i < categoriasOrdenadas.length; i++)
            _colorDe(categoriasOrdenadas[i].key, i),
        ];
        final comprometido = estado.costoActividadesPendientes;
        final sinPresupuesto = estado.presupuestoSemanal <= 0;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            // ---- Tarjeta principal ----
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: degradadoAzul,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    excedido ? 'Te pasaste por' : 'Te quedan',
                    style: TextStyle(color: Colors.white.withOpacity(0.85)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pesos(disponible.abs()),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: avance,
                      minHeight: 10,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: AlwaysStoppedAnimation(
                        excedido ? Paleta.rojo : Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text('Gastado ${pesos(estado.totalGastado)}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text('de ${pesos(estado.presupuestoSemanal)}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ---- Semáforo: cuánto puedes gastar hoy ----
            if (sinPresupuesto)
              Tarjeta(
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet_outlined,
                        color: Paleta.azulOscuro, size: 30),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Define con cuánto dinero cuentas esta semana para encender tu semáforo.',
                        style: TextStyle(height: 1.35),
                      ),
                    ),
                    TextButton(
                      onPressed: () => editarPresupuesto(context),
                      child: const Text('Definir'),
                    ),
                  ],
                ),
              )
            else
              Tarjeta(
                child: Row(
                  children: [
                    _Semaforo(color: colorBarra),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            excedido
                                ? 'Te pasaste · Sin margen para los próximos días'
                                : '${avance > 0.8 ? 'Con cuidado' : 'Vas bien'} · Hoy puedes gastar ${pesos(estado.disponiblePorDia)}',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: excedido ? Paleta.rojo : null),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            estado.diasRestantes == 1
                                ? 'Hoy es el último día de la semana'
                                : 'Quedan ${estado.diasRestantes} días contando hoy',
                            style: TextStyle(color: colorSuave(context)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // ---- Racha ----
            const SizedBox(height: 14),
            _TarjetaRacha(hayGastos: estado.gastos.isNotEmpty),

            // ---- Domingo: resumen de la semana ----
            if (DateTime.now().weekday == DateTime.sunday &&
                !sinPresupuesto) ...[
              const SizedBox(height: 14),
              Tarjeta(
                child: Row(
                  children: [
                    const Icon(Icons.celebration_outlined,
                        color: Paleta.azulOscuro, size: 30),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Tu semana en resumen ya está lista.',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CloseWeekScreen()),
                      ),
                      child: const Text('Ver'),
                    ),
                  ],
                ),
              ),
            ],

            // ---- Aviso de actividades ----
            if (comprometido > 0) ...[
              const SizedBox(height: 14),
              Tarjeta(
                child: Row(
                  children: [
                    Icon(
                      comprometido > disponible
                          ? Icons.warning_amber_rounded
                          : Icons.event_available,
                      color: comprometido > disponible
                          ? Paleta.ambar
                          : Paleta.azulOscuro,
                      size: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        comprometido > disponible
                            ? 'Tus actividades pendientes cuestan ${pesos(comprometido)} y no te alcanza.'
                            : 'Tus actividades pendientes cuestan ${pesos(comprometido)}. Te alcanza.',
                        style: const TextStyle(fontSize: 14, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // ---- Gasto por categoría ----
            const SizedBox(height: 18),
            const Text('Gasto por categoría',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            if (categoriasOrdenadas.isEmpty)
              Tarjeta(
                child: EstadoVacio(
                  icono: Icons.receipt_long_outlined,
                  texto:
                      'Aún no registras gastos esta semana.\n¡Toca + para anotar el primero!',
                  textoBoton: 'Registrar gasto',
                  alPresionar: () => mostrarFormularioGasto(context),
                ),
              )
            else
              Tarjeta(
                child: Column(
                  children: [
                    // Gráfica de dona con el total al centro.
                    SizedBox(
                      height: 150,
                      width: 150,
                      child: CustomPaint(
                        painter: _GraficaDona(
                          valores: [
                            for (final e in categoriasOrdenadas) e.value
                          ],
                          colores: coloresCategorias,
                          fondo: colorCampo(context),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Total',
                                  style: TextStyle(
                                      color: colorSuave(context),
                                      fontSize: 12)),
                              Text(
                                pesos(estado.totalGastado),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < categoriasOrdenadas.length; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: coloresCategorias[i],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: Text(categoriasOrdenadas[i].key)),
                                Text(pesos(categoriasOrdenadas[i].value),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: estado.totalGastado <= 0
                                    ? 0
                                    : categoriasOrdenadas[i].value /
                                        estado.totalGastado,
                                minHeight: 7,
                                backgroundColor: colorCampo(context),
                                valueColor: AlwaysStoppedAnimation(
                                    coloresCategorias[i]),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

            // ---- En qué se gastó ----
            if (estado.gastos.isNotEmpty) ...[
              const SizedBox(height: 18),
              const Text('En qué se gastó',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Tarjeta(
                child: Column(
                  children: [
                    for (final g in estado.gastos.take(_maxGastosVisibles))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(g.concepto,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${g.nombreCategoria} · ${formatoFechaHora(g.fecha)}${g.esHormiga ? ' · Hormiga' : ''}',
                                    style: TextStyle(
                                        color: colorSuave(context),
                                        fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text('-${pesos(g.monto)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: Paleta.rojo)),
                          ],
                        ),
                      ),
                    if (estado.gastos.length > _maxGastosVisibles)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'y ${estado.gastos.length - _maxGastosVisibles} más en la pestaña Gastos',
                          style: TextStyle(
                              color: colorSuave(context), fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Semáforo vertical: se enciende la luz del color actual.
class _Semaforo extends StatelessWidget {
  const _Semaforo({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF263240),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final luz in const [Paleta.rojo, Paleta.ambar, Paleta.verde])
            Container(
              width: 14,
              height: 14,
              margin: const EdgeInsets.symmetric(vertical: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: luz == color ? luz : luz.withOpacity(0.2),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tarjeta con los días seguidos registrando gastos.
class _TarjetaRacha extends StatelessWidget {
  const _TarjetaRacha({required this.hayGastos});

  final bool hayGastos;

  @override
  Widget build(BuildContext context) {
    final racha = preferencias.racha;
    final hoy = preferencias.registroHoy;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LogrosScreen()),
      ),
      child: Tarjeta(
        child: Row(
          children: [
            Icon(Icons.local_fire_department,
                color: racha > 0 ? Paleta.ambar : Paleta.azulClaro, size: 32),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    racha == 1 ? '1 día seguido' : '$racha días seguidos',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hoy
                        ? '¡Ya registraste hoy! Sigue así.'
                        : hayGastos
                            ? 'Aún no registras gastos hoy. Toca + para mantener tu racha.'
                            : 'Registra un gasto hoy para empezar tu racha.',
                    style: TextStyle(color: colorSuave(context)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

/// Gráfica de dona sencilla dibujada a mano (sin paquetes extra).
class _GraficaDona extends CustomPainter {
  _GraficaDona({
    required this.valores,
    required this.colores,
    required this.fondo,
  });

  final List<double> valores;
  final List<Color> colores;
  final Color fondo;

  @override
  void paint(Canvas canvas, Size size) {
    final grosor = size.shortestSide * 0.16;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - grosor / 2,
    );
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = grosor;
    canvas.drawArc(rect, 0, 2 * math.pi, false, pincel..color = fondo);

    final total = valores.fold<double>(0, (s, v) => s + v);
    if (total <= 0) return;
    var inicio = -math.pi / 2;
    for (var i = 0; i < valores.length; i++) {
      final barrido = valores[i] / total * 2 * math.pi;
      canvas.drawArc(rect, inicio, barrido, false, pincel..color = colores[i]);
      inicio += barrido;
    }
  }

  @override
  bool shouldRepaint(_GraficaDona viejo) => true;
}
