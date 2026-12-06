import 'package:flutter_test/flutter_test.dart';
import 'package:gasta_bien/app_state.dart';
import 'package:gasta_bien/models.dart';
import 'package:gasta_bien/theme.dart';
import 'package:gasta_bien/widgets/comunes.dart';

void main() {
  group('validarContrasena', () {
    test('acepta una contraseña completa', () {
      expect(validarContrasena('Abc123!x'), isNull);
    });

    test('rechaza las que incumplen alguna regla', () {
      expect(validarContrasena('Ab1!'), isNotNull); // menos de 8
      expect(validarContrasena('abc123!x'), isNotNull); // sin mayúscula
      expect(validarContrasena('ABC123!X'), isNotNull); // sin minúscula
      expect(validarContrasena('Abcdefg!'), isNotNull); // sin número
      expect(validarContrasena('Abcdefg1'), isNotNull); // sin signo
      expect(validarContrasena('Abcdef1ñ'), isNotNull); // la ñ no es signo
    });
  });

  group('gasto de una actividad', () {
    test('al marcarla como gastada baja el dinero disponible', () {
      final state = AppState();
      state.definirPresupuesto(1000);
      state.agregarActividad('Cine', 3, 150, categoria: Categoria.ocio);
      final actividad = state.actividades.single;

      state.registrarActividadRealizada(actividad, 120,
          esHormiga: true,
          categoria: Categoria.comida,
          cambiarCategoria: true);

      expect(state.disponible, 880);
      expect(state.gastos.single.categoria, Categoria.comida);
      expect(state.gastosHormiga, hasLength(1));
      expect(state.totalHormiga, 120);

      state.marcarActividadPendiente(actividad);
      expect(state.disponible, 1000);
      expect(state.gastos, isEmpty);
    });
  });

  test('las fechas salen con día, mes y hora legibles', () {
    final fecha = DateTime(2026, 11, 26, 20, 35);
    expect(formatoFecha(fecha), '26 nov 2026');
    expect(formatoFechaHora(fecha), '26 nov 2026 · 8:35 PM');
    expect(formatoFechaHora(DateTime(2026, 1, 5, 0, 5)), '05 ene 2026 · 12:05 AM');
  });
}
