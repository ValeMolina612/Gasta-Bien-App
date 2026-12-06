import 'package:flutter_test/flutter_test.dart';
import 'package:gasta_bien/app_state.dart';
import 'package:gasta_bien/models.dart';
import 'package:gasta_bien/preferencias.dart';
import 'package:gasta_bien/theme.dart';

void main() {
  test('administra gastos fijos y conserva la semana cerrada', () {
    final state = AppState();
    state.definirPresupuesto(2000);
    state.guardarGastoFijo('Renta', 800);
    expect(state.totalGastosFijos, 800);
    state.alternarGastoFijo(state.gastosFijos.single);
    expect(state.totalGastosFijos, 0);

    state.agregarActividad('Comida', 2, 150, categoria: Categoria.comida);
    final actividad = state.actividades.single;
    state.actualizarActividad(
      actividad,
      nombre: actividad.nombre,
      dia: actividad.dia,
      costo: actividad.costo,
      categoria: actividad.categoria,
      estado: EstadoActividad.realizada,
      montoReal: 140,
      esHormiga: true,
    );
    state.cerrarSemana();

    expect(state.historial, hasLength(1));
    expect(state.historial.single.actividades.single.montoReal, 140);
    expect(state.actividades, isEmpty);
  });

  test('registra aportaciones y retiros de ahorro', () {
    final state = AppState();
    state.guardarMeta('Laptop', 1000);
    state.agregarMovimientoAhorro(300, false, 'Primer aporte');
    state.agregarMovimientoAhorro(50, true, 'Emergencia');
    expect(state.meta!.ahorrado, 250);
    expect(state.movimientosAhorro, hasLength(2));
  });

  test('al quitar la meta se borran sus aportaciones y retiros', () {
    final state = AppState();
    state.guardarMeta('Laptop', 1000);
    state.agregarMovimientoAhorro(300, false, 'Aporte');
    state.agregarMovimientoAhorro(50, true, 'Retiro');
    state.eliminarMeta();
    expect(state.meta, isNull);
    expect(state.movimientosAhorro, isEmpty);
    state.guardarMeta('Carro', 600000);
    expect(state.meta!.ahorrado, 0);
    expect(state.movimientosAhorro, isEmpty);
  });

  test('cerrar semana guarda fechas de lunes a domingo sin repetirse', () {
    final state = AppState();
    state.definirPresupuesto(1000);
    state.cerrarSemana();
    state.definirPresupuesto(1000);
    state.cerrarSemana();

    final reciente = state.historial[0];
    final anterior = state.historial[1];
    expect(anterior.inicio.weekday, DateTime.monday);
    expect(anterior.fin.weekday, DateTime.sunday);
    expect(anterior.fin.difference(anterior.inicio).inDays, 6);
    expect(reciente.inicio.difference(anterior.inicio).inDays, 7);

    final hoy = DateTime.now();
    final lunes = DateTime(hoy.year, hoy.month, hoy.day - (hoy.weekday - 1));
    expect(anterior.inicio, lunes);
  });

  test('deshacer: un gasto eliminado se puede restaurar', () {
    final state = AppState();
    state.definirPresupuesto(500);
    final gasto = state.agregarGasto('Café', 35, Categoria.comida);
    state.eliminarGasto(gasto.id);
    expect(state.gastos, isEmpty);
    state.restaurarGasto(gasto);
    expect(state.gastos.single.concepto, 'Café');
    expect(state.disponible, 465);
  });

  test('la racha cuenta días seguidos con gastos', () {
    final prefs = Preferencias();
    final hoy = DateTime.now();
    prefs.registrarDias([
      hoy,
      DateTime(hoy.year, hoy.month, hoy.day - 1),
      DateTime(hoy.year, hoy.month, hoy.day - 2),
      DateTime(hoy.year, hoy.month, hoy.day - 4),
    ]);
    expect(prefs.registroHoy, isTrue);
    expect(prefs.racha, 3);
    expect(prefs.diasConRegistro.contains(claveDia(hoy)), isTrue);
  });
}
