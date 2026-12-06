import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'theme.dart';

/// Ajustes y datos que solo viven en este teléfono (no se suben a Supabase):
/// tema, tamaño de letra, tutorial, racha, logros, atajos y avisos enviados.
///
/// Solo avisa a sus oyentes cuando cambia algo de la apariencia (tema o
/// letra), que es lo único que necesita reconstruir toda la app.
class Preferencias extends ChangeNotifier {
  SharedPreferences? _p;
  String _usuario = 'local';

  bool modoOscuro = false;
  bool letraGrande = false;
  bool tourVisto = false;

  /// Días (2026-11-28) en los que se registró al menos un gasto.
  final Set<String> diasConRegistro = {};

  /// Ids de los logros desbloqueados.
  final Set<String> logros = {};

  /// Gastos frecuentes para registrar con un toque.
  final List<Atajo> atajos = [];

  /// Lee los ajustes guardados. Si falla (por ejemplo en pruebas), la app
  /// sigue funcionando con los valores por defecto.
  Future<void> iniciar() async {
    try {
      _p = await SharedPreferences.getInstance();
    } catch (e) {
      debugPrint('No se pudieron leer las preferencias: $e');
      return;
    }
    modoOscuro = _p?.getBool('modo_oscuro') ?? false;
    letraGrande = _p?.getBool('letra_grande') ?? false;
    tourVisto = _p?.getBool('tour_visto') ?? false;
    notifyListeners();
  }

  /// Carga la racha, los logros y los atajos de la cuenta con sesión.
  void cargarUsuario(String? correo) {
    _usuario = (correo == null || correo.trim().isEmpty)
        ? 'local'
        : correo.trim().toLowerCase();
    diasConRegistro
      ..clear()
      ..addAll(_p?.getStringList(_k('dias')) ?? const <String>[]);
    logros
      ..clear()
      ..addAll(_p?.getStringList(_k('logros')) ?? const <String>[]);
    atajos.clear();
    for (final texto in _p?.getStringList(_k('atajos')) ?? const <String>[]) {
      try {
        atajos.add(
            Atajo.desdeMapa(Map<String, dynamic>.from(jsonDecode(texto) as Map)));
      } catch (_) {
        // Un atajo dañado se ignora.
      }
    }
  }

  String _k(String clave) => '${_usuario}_$clave';

  // ---------------- Apariencia ----------------

  void cambiarModoOscuro(bool valor) {
    modoOscuro = valor;
    _p?.setBool('modo_oscuro', valor);
    notifyListeners();
  }

  void cambiarLetraGrande(bool valor) {
    letraGrande = valor;
    _p?.setBool('letra_grande', valor);
    notifyListeners();
  }

  void marcarTourVisto() {
    tourVisto = true;
    _p?.setBool('tour_visto', true);
  }

  // ---------------- Racha ----------------

  /// Agrega los días en que hubo gastos.
  void registrarDias(Iterable<DateTime> fechas) {
    final antes = diasConRegistro.length;
    diasConRegistro.addAll(fechas.map(claveDia));
    if (diasConRegistro.length != antes) {
      _p?.setStringList(_k('dias'), diasConRegistro.toList());
    }
  }

  bool get registroHoy => diasConRegistro.contains(claveDia(DateTime.now()));

  /// Días seguidos con registro. Si hoy aún no hay gastos, la racha cuenta
  /// hasta ayer para no perderla antes de que termine el día.
  int get racha {
    final hoy = DateTime.now();
    var dia = DateTime(hoy.year, hoy.month, hoy.day);
    if (!diasConRegistro.contains(claveDia(dia))) {
      dia = DateTime(dia.year, dia.month, dia.day - 1);
    }
    var total = 0;
    while (diasConRegistro.contains(claveDia(dia))) {
      total++;
      dia = DateTime(dia.year, dia.month, dia.day - 1);
    }
    return total;
  }

  // ---------------- Logros ----------------

  /// Guarda los logros cumplidos y devuelve solo los que son nuevos.
  List<String> desbloquear(Iterable<String> cumplidos) {
    final nuevos = cumplidos.where((id) => !logros.contains(id)).toList();
    if (nuevos.isNotEmpty) {
      logros.addAll(nuevos);
      _p?.setStringList(_k('logros'), logros.toList());
    }
    return nuevos;
  }

  // ---------------- Gastos frecuentes ----------------

  void agregarAtajo(Atajo atajo) {
    final repetido = atajos.any((a) =>
        a.concepto.toLowerCase() == atajo.concepto.toLowerCase() &&
        a.monto == atajo.monto);
    if (repetido) return;
    atajos.add(atajo);
    _guardarAtajos();
  }

  void quitarAtajo(Atajo atajo) {
    atajos.remove(atajo);
    _guardarAtajos();
  }

  void _guardarAtajos() {
    _p?.setStringList(
        _k('atajos'), [for (final a in atajos) jsonEncode(a.aMapa())]);
  }

  // ---------------- Avisos del presupuesto ----------------

  /// Último nivel avisado en la semana (0 = nada, 1 = 80 %, 2 = excedido).
  int nivelAvisado(String semana) => _p?.getInt(_k('aviso_$semana')) ?? 0;

  void guardarNivelAvisado(String semana, int nivel) {
    _p?.setInt(_k('aviso_$semana'), nivel);
  }
}

/// Instancia única usada por toda la app.
final Preferencias preferencias = Preferencias();
