import 'dart:async';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../preferencias.dart';
import '../services/notificaciones.dart';
import '../theme.dart';
import '../widgets/dialogo_presupuesto.dart';
import 'activities_tab.dart';
import 'expenses_tab.dart';
import 'logros_screen.dart';
import 'management_screens.dart';
import 'savings_tab.dart';
import 'summary_tab.dart';
import 'tour_screen.dart';
import 'welcome_screen.dart';

/// Contenedor principal con la barra de navegación inferior.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indice = 0;

  static const _titulos = [
    'Resumen',
    'Gastos',
    'Actividades',
    'Ahorro',
    'Más opciones',
  ];

  static const _paginas = <Widget>[
    SummaryTab(),
    ExpensesTab(),
    ActivitiesTab(),
    SavingsTab(),
    MoreScreen(),
  ];

  @override
  void initState() {
    super.initState();
    preferencias.cargarUsuario(estado.usuario?.correo);
    // La primera revisión es silenciosa: guarda la racha, los logros que ya
    // se tenían y el nivel del presupuesto sin mostrar avisos.
    _revisar(avisar: false);
    estado.addListener(_alCambiarEstado);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || preferencias.tourVisto) return;
      Navigator.of(context).push(
        MaterialPageRoute(
            fullscreenDialog: true, builder: (_) => const TourScreen()),
      );
    });
  }

  @override
  void dispose() {
    estado.removeListener(_alCambiarEstado);
    super.dispose();
  }

  void _alCambiarEstado() => _revisar(avisar: true);

  /// Actualiza la racha, revisa logros nuevos y avisa si el presupuesto se
  /// está acabando. Se llama cada vez que cambia algo en la app.
  void _revisar({required bool avisar}) {
    if (!mounted || estado.usuario == null) return;
    preferencias.registrarDias(estado.gastos.map((g) => g.fecha));

    final nuevos = preferencias.desbloquear(logrosCumplidos());
    if (avisar) {
      for (final id in nuevos) {
        final logro = logroPorId(id);
        if (logro != null) _aviso('🏆 Logro desbloqueado: ${logro.titulo}');
      }
    }
    _revisarPresupuesto(avisar: avisar);
  }

  void _revisarPresupuesto({required bool avisar}) {
    final presupuesto = estado.presupuestoSemanal;
    if (presupuesto <= 0) return;
    final uso = estado.totalGastado / presupuesto;
    final nivel = estado.disponible < 0 ? 2 : (uso >= 0.8 ? 1 : 0);
    final semana = claveDia(estado.inicioSemana);
    final anterior = preferencias.nivelAvisado(semana);
    if (nivel == anterior) return;
    preferencias.guardarNivelAvisado(semana, nivel);
    // Solo se avisa cuando el nivel sube (no al subir el presupuesto).
    if (!avisar || nivel < anterior || nivel == 0) return;

    final dias = estado.diasRestantes;
    final texto = nivel == 2
        ? 'Te pasaste de tu presupuesto por ${pesos(-estado.disponible)}. Revisa tus gastos de los próximos días.'
        : 'Ya usaste el ${(uso * 100).floor()}% de tu presupuesto. Te quedan ${pesos(estado.disponible)} para $dias ${dias == 1 ? 'día' : 'días'}.';
    _aviso(texto);
    if (estado.recordatorioActivo) {
      unawaited(Notificaciones.instancia.mostrarAhora('Gasta Bien', texto));
    }
  }

  /// Aviso en pantalla. Se muestra después del cuadro actual y se forma en
  /// fila, así no tapa el «Deshacer» del gasto que se acaba de guardar.
  void _aviso(String texto) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(texto),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _cerrarSesion() async {
    unawaited(Notificaciones.instancia.cancelar());
    await estado.cerrarSesionNube();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (ruta) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // El botón rápido aparece en las pestañas que no tienen su propio botón.
    final conBotonRapido = _indice == 0 || _indice == 3 || _indice == 4;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titulos[_indice],
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Paleta.azulOscuro,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            iconColor: Colors.white,
            onSelected: (valor) {
              if (valor == 'presupuesto') editarPresupuesto(context);
              if (valor == 'salir') _cerrarSesion();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'presupuesto',
                child: Text('Cambiar presupuesto'),
              ),
              PopupMenuItem(value: 'salir', child: Text('Cerrar sesión')),
            ],
          ),
        ],
      ),
      body: IndexedStack(index: _indice, children: _paginas),
      floatingActionButton: conBotonRapido
          ? FloatingActionButton(
              heroTag: 'fab_rapido',
              tooltip: 'Registrar gasto',
              onPressed: () => mostrarFormularioGasto(context),
              backgroundColor: Paleta.azulOscuro,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Resumen',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Gastos',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note),
            label: 'Actividades',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings),
            label: 'Ahorro',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Más',
          ),
        ],
      ),
    );
  }
}
