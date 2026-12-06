import 'package:flutter/material.dart';

import '../app_state.dart';
import '../preferencias.dart';
import '../theme.dart';
import '../widgets/comunes.dart';

/// Un logro que se desbloquea al usar bien la app.
class Logro {
  const Logro(this.id, this.titulo, this.descripcion, this.icono);

  final String id;
  final String titulo;
  final String descripcion;
  final IconData icono;
}

const List<Logro> listaLogros = [
  Logro('primer_gasto', 'Primer paso', 'Registra tu primer gasto.',
      Icons.flag_outlined),
  Logro('racha_3', 'Racha de 3 días', 'Registra gastos 3 días seguidos.',
      Icons.local_fire_department_outlined),
  Logro('racha_7', 'Semana completa', 'Registra gastos 7 días seguidos.',
      Icons.whatshot_outlined),
  Logro('frecuente', 'Atajo listo', 'Guarda un gasto frecuente.',
      Icons.star_outline),
  Logro('planeador', 'Planeador', 'Planea 3 actividades en la semana.',
      Icons.event_available_outlined),
  Logro('primer_ahorro', 'Alcancía', 'Haz tu primera aportación de ahorro.',
      Icons.savings_outlined),
  Logro('meta_cumplida', 'Meta cumplida',
      'Junta el total de tu meta de ahorro.', Icons.emoji_events_outlined),
  Logro('semana_sin_pasarte', 'Primera semana sin pasarte',
      'Cierra una semana sin gastar más de tu presupuesto.',
      Icons.verified_outlined),
];

Logro? logroPorId(String id) {
  for (final l in listaLogros) {
    if (l.id == id) return l;
  }
  return null;
}

/// Ids de los logros que se cumplen con los datos actuales.
List<String> logrosCumplidos() {
  final cumplidos = <String>[];
  if (estado.gastos.isNotEmpty || estado.historial.any((s) => s.gastado > 0)) {
    cumplidos.add('primer_gasto');
  }
  final racha = preferencias.racha;
  if (racha >= 3) cumplidos.add('racha_3');
  if (racha >= 7) cumplidos.add('racha_7');
  if (preferencias.atajos.isNotEmpty) cumplidos.add('frecuente');
  if (estado.actividades.length >= 3) cumplidos.add('planeador');
  if (estado.movimientosAhorro.any((m) => !m.esRetiro)) {
    cumplidos.add('primer_ahorro');
  }
  final meta = estado.meta;
  if (meta != null && meta.avance >= 1) cumplidos.add('meta_cumplida');
  if (estado.historial
      .any((s) => s.presupuesto > 0 && s.gastado <= s.presupuesto)) {
    cumplidos.add('semana_sin_pasarte');
  }
  return cumplidos;
}

/// Pantalla con la racha y todos los logros.
class LogrosScreen extends StatelessWidget {
  const LogrosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final racha = preferencias.racha;
    final obtenidos =
        listaLogros.where((l) => preferencias.logros.contains(l.id)).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Logros y racha'),
        backgroundColor: Paleta.azulOscuro,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: degradadoAzul,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department,
                    color: Colors.white, size: 54),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        racha == 1 ? '1 día seguido' : '$racha días seguidos',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        preferencias.registroHoy
                            ? '¡Ya registraste hoy! Vuelve mañana.'
                            : 'Registra un gasto hoy para no perder tu racha.',
                        style: TextStyle(color: Colors.white.withOpacity(0.9)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('$obtenidos de ${listaLogros.length} logros',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          for (final l in listaLogros) ...[
            Tarjeta(
              padding: EdgeInsets.zero,
              child: _FilaLogro(
                  logro: l, obtenido: preferencias.logros.contains(l.id)),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _FilaLogro extends StatelessWidget {
  const _FilaLogro({required this.logro, required this.obtenido});

  final Logro logro;
  final bool obtenido;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor:
            obtenido ? Paleta.ambar : Paleta.azulClaro.withOpacity(0.35),
        child: Icon(obtenido ? logro.icono : Icons.lock_outline,
            color: obtenido ? Colors.white : Paleta.azulOscuro),
      ),
      title: Text(logro.titulo,
          style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(logro.descripcion),
      trailing: obtenido
          ? const Icon(Icons.check_circle, color: Paleta.verde)
          : null,
    );
  }
}
