import 'dart:async';

import 'package:flutter/foundation.dart';

import 'models.dart';
import 'services/nube.dart';

String _t(dynamic v) => v?.toString() ?? '';
double _n(dynamic v) => (v as num?)?.toDouble() ?? 0;
int _i(dynamic v) => (v as num?)?.toInt() ?? 0;
String _soloFecha(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
/// Convierte '2026-11-23' (columna date) en esa fecha a medianoche local.
DateTime _fechaLocal(dynamic v) {
  final d = DateTime.parse(_t(v).substring(0, 10));
  return DateTime(d.year, d.month, d.day);
}
Categoria _categoriaDe(dynamic v) => Categoria.values
    .firstWhere((c) => c.name == v, orElse: () => Categoria.otro);

/// Estado global de la app. Con Supabase configurado, cada cambio se guarda
/// en la nube; sin configurar, vive solo en memoria.
class AppState extends ChangeNotifier {
  Usuario? _registrado;
  Usuario? usuario; // sesión activa

  double presupuestoSemanal = 0;
  final List<Gasto> gastos = [];
  final List<Actividad> actividades = [];
  final List<GastoFijo> gastosFijos = [];
  final List<CategoriaPersonalizada> categorias = [];
  final List<SemanaGuardada> historial = [];
  final List<MovimientoAhorro> movimientosAhorro = [];
  DateTime inicioSemana = _lunesDeHoy();
  MetaAhorro? meta;
  final List<ElementoLista> lista = [];

  // Recordatorio diario para registrar gastos.
  bool recordatorioActivo = true;
  int horaRecordatorio = 20;
  int minutoRecordatorio = 0;

  static DateTime _lunesDeHoy() {
    final hoy = DateTime.now();
    return DateTime(hoy.year, hoy.month, hoy.day - (hoy.weekday - 1));
  }

  int _siguienteId = 1;
  int _nuevoId() => _siguienteId++;

  // ---------------- Base de datos (Supabase) ----------------

  /// True cuando hay una sesión de Supabase cargada y los cambios se guardan.
  bool sesionNube = false;
  bool _cargando = false;
  Timer? _temporizador;
  Future<void> _cola = Future<void>.value();
  DateTime? ultimaSincronizacion;
  String? errorNube;

  /// Cada cambio en la app avisa a las pantallas Y programa el guardado.
  @override
  void notifyListeners() {
    super.notifyListeners();
    _programarGuardado();
  }

  void _programarGuardado() {
    if (!Nube.activa || !sesionNube || _cargando) return;
    _temporizador?.cancel();
    _temporizador = Timer(const Duration(milliseconds: 700), () {
      _cola = _cola.then((_) => _guardarEnNube());
    });
  }

  /// Fuerza un guardado inmediato (botón «Sincronizar ahora»).
  Future<void> sincronizarAhora() {
    _temporizador?.cancel();
    _cola = _cola.then((_) => _guardarEnNube());
    return _cola;
  }

  /// Crea la cuenta (en Supabase si está configurado). Devuelve null si salió
  /// bien o el mensaje de error.
  Future<String?> registrarCuenta(Usuario nuevo) async {
    if (!Nube.activa) {
      registrar(nuevo);
      return null;
    }
    final error = await Nube.registrar(
      correo: nuevo.correo,
      contrasena: nuevo.contrasena,
      nombre: nuevo.nombre,
      municipio: nuevo.municipio,
    );
    if (error != null) return error;
    try {
      await cargarDeNube();
    } catch (e) {
      debugPrint('Error al preparar la cuenta nueva: $e');
      return 'La cuenta se creó, pero no se pudo preparar tu información. '
          'Revisa que ejecutaste el SQL del manual e inicia sesión.';
    }
    return null;
  }

  /// Inicia sesión. Devuelve null si salió bien o el mensaje de error.
  Future<String?> iniciarSesionCuenta(String correo, String contrasena) async {
    if (!Nube.activa) {
      if (!hayCuenta) return 'Aún no hay una cuenta. Crea una primero.';
      return iniciarSesion(correo, contrasena)
          ? null
          : 'Correo o contraseña incorrectos';
    }
    final error = await Nube.iniciarSesion(correo.trim(), contrasena);
    if (error != null) return error;
    try {
      await cargarDeNube();
    } catch (e) {
      debugPrint('Error al cargar los datos: $e');
      return 'No se pudieron cargar tus datos. Revisa tu internet y que '
          'ejecutaste el SQL del manual.';
    }
    return null;
  }

  /// Cierra sesión: guarda lo pendiente, sale de Supabase y limpia la pantalla.
  Future<void> cerrarSesionNube() async {
    _temporizador?.cancel();
    if (Nube.activa) {
      if (sesionNube) {
        _cola = _cola.then((_) => _guardarEnNube());
        await _cola;
      }
      await Nube.cerrarSesion();
      sesionNube = false;
      _limpiarDatos();
    }
    usuario = null;
    super.notifyListeners();
  }

  void _limpiarDatos() {
    presupuestoSemanal = 0;
    gastos.clear();
    actividades.clear();
    gastosFijos.clear();
    categorias.clear();
    historial.clear();
    movimientosAhorro.clear();
    lista.clear();
    meta = null;
    inicioSemana = _lunesDeHoy();
  }

  Map<String, dynamic> _actividadAMapa(Actividad a) => {
        'id': a.id,
        'nombre': a.nombre,
        'dia': a.dia,
        'costo': a.costo,
        'categoria': a.categoria.name,
        'categoria_personalizada': a.categoriaPersonalizada,
        'estado': a.estado.name,
        'monto_real': a.montoReal,
        'es_hormiga': a.esHormiga,
      };

  Actividad _actividadDeMapa(Map<String, dynamic> m) => Actividad(
        id: _i(m['id']),
        nombre: _t(m['nombre']),
        dia: _i(m['dia']),
        costo: _n(m['costo']),
        categoria: _categoriaDe(m['categoria']),
        categoriaPersonalizada: m['categoria_personalizada'] as String?,
        estado: EstadoActividad.values.firstWhere(
            (e) => e.name == m['estado'],
            orElse: () => EstadoActividad.pendiente),
        montoReal: m['monto_real'] == null ? null : _n(m['monto_real']),
        esHormiga: m['es_hormiga'] == true,
      );

  /// Descarga TODOS los datos del usuario desde Supabase.
  /// Lanza una excepción si algo falla (y en ese caso no cambia nada).
  Future<void> cargarDeNube() async {
    sesionNube = false;
    _cargando = true;
    try {
      final perfil = await Nube.leerPerfil();
      final fGastos = await Nube.leer('gastos');
      final fActividades = await Nube.leer('actividades');
      final fFijos = await Nube.leer('gastos_fijos');
      final fCategorias = await Nube.leer('categorias');
      final fSemanas = await Nube.leer('semanas');
      final fAhorro = await Nube.leer('movimientos_ahorro');
      final fLista = await Nube.leer('lista');

      _limpiarDatos();

      usuario = Usuario(
        nombre: _t(perfil?['nombre']).isNotEmpty
            ? _t(perfil?['nombre'])
            : _t(Nube.metadato('nombre')),
        correo: Nube.correo ?? '',
        contrasena: '',
        municipio: _t(perfil?['municipio']).isNotEmpty
            ? _t(perfil?['municipio'])
            : _t(Nube.metadato('municipio')),
      );

      if (perfil != null) {
        presupuestoSemanal = _n(perfil['presupuesto_semanal']);
        if (perfil['inicio_semana'] != null) {
          inicioSemana = _fechaLocal(perfil['inicio_semana']);
        }
        if (perfil['meta_nombre'] != null) {
          meta = MetaAhorro(
            nombre: _t(perfil['meta_nombre']),
            objetivo: _n(perfil['meta_objetivo']),
            ahorrado: _n(perfil['meta_ahorrado']),
          );
        }
        recordatorioActivo = perfil['recordatorio_activo'] != false;
        horaRecordatorio = perfil['hora_recordatorio'] == null
            ? 20
            : _i(perfil['hora_recordatorio']);
        minutoRecordatorio = _i(perfil['minuto_recordatorio']);
      }

      for (final m in fGastos) {
        gastos.add(Gasto(
          id: _i(m['id']),
          concepto: _t(m['concepto']),
          monto: _n(m['monto']),
          categoria: _categoriaDe(m['categoria']),
          categoriaPersonalizada: m['categoria_personalizada'] as String?,
          fecha: DateTime.parse(_t(m['fecha'])).toLocal(),
          actividadId: m['actividad_id'] == null ? null : _i(m['actividad_id']),
          esHormiga: m['es_hormiga'] == true,
        ));
      }
      gastos.sort((a, b) => b.fecha.compareTo(a.fecha));

      for (final m in fActividades) {
        actividades.add(_actividadDeMapa(m));
      }
      actividades.sort((a, b) => a.dia.compareTo(b.dia));

      for (final m in fFijos) {
        gastosFijos.add(GastoFijo(
            id: _i(m['id']),
            nombre: _t(m['nombre']),
            monto: _n(m['monto']),
            activo: m['activo'] != false));
      }
      for (final m in fCategorias) {
        categorias.add(CategoriaPersonalizada(
            id: _i(m['id']),
            nombre: _t(m['nombre']),
            activa: m['activa'] != false));
      }
      for (final m in fSemanas) {
        historial.add(SemanaGuardada(
          inicio: _fechaLocal(m['inicio']),
          fin: _fechaLocal(m['fin']),
          presupuesto: _n(m['presupuesto']),
          gastado: _n(m['gastado']),
          ahorro: _n(m['ahorro']),
          actividades: [
            for (final a in (m['actividades'] as List? ?? const []))
              _actividadDeMapa(Map<String, dynamic>.from(a as Map))
          ],
        ));
      }
      historial.sort((a, b) => b.inicio.compareTo(a.inicio));

      for (final m in fAhorro) {
        movimientosAhorro.add(MovimientoAhorro(
          id: _i(m['id']),
          monto: _n(m['monto']),
          fecha: DateTime.parse(_t(m['fecha'])).toLocal(),
          esRetiro: m['es_retiro'] == true,
          nota: _t(m['nota']),
        ));
      }
      movimientosAhorro.sort((a, b) => b.fecha.compareTo(a.fecha));

      for (final m in fLista) {
        lista.add(ElementoLista(
            id: _i(m['id']), texto: _t(m['texto']), hecho: m['hecho'] == true));
      }
      lista.sort((a, b) => a.id.compareTo(b.id));

      // Cuenta nueva: se crea la lista de control inicial.
      if (perfil == null && lista.isEmpty) _cargarListaInicial();

      // Que los ids nuevos no choquen con los que ya existen.
      var maximo = 0;
      for (final id in [
        ...gastos.map((x) => x.id),
        ...actividades.map((x) => x.id),
        ...gastosFijos.map((x) => x.id),
        ...categorias.map((x) => x.id),
        ...movimientosAhorro.map((x) => x.id),
        ...lista.map((x) => x.id),
      ]) {
        if (id > maximo) maximo = id;
      }
      if (maximo >= _siguienteId) _siguienteId = maximo + 1;

      sesionNube = true;
      errorNube = null;
    } finally {
      _cargando = false;
    }
    super.notifyListeners();
    // Cuenta nueva: guarda el perfil y la lista inicial.
    _programarGuardado();
  }

  Future<void> _guardarEnNube() async {
    if (!sesionNube || !Nube.activa) return;

    // Primero se arma una "foto" de los datos y luego se envía.
    final perfil = <String, dynamic>{
      'nombre': usuario?.nombre ?? '',
      'municipio': usuario?.municipio ?? '',
      'presupuesto_semanal': presupuestoSemanal,
      'inicio_semana': _soloFecha(inicioSemana),
      'meta_nombre': meta?.nombre,
      'meta_objetivo': meta?.objetivo,
      'meta_ahorrado': meta?.ahorrado ?? 0,
      'recordatorio_activo': recordatorioActivo,
      'hora_recordatorio': horaRecordatorio,
      'minuto_recordatorio': minutoRecordatorio,
      'actualizado': DateTime.now().toUtc().toIso8601String(),
    };
    final fCategorias = [
      for (final c in categorias)
        {'id': c.id, 'nombre': c.nombre, 'activa': c.activa}
    ];
    final fFijos = [
      for (final g in gastosFijos)
        {'id': g.id, 'nombre': g.nombre, 'monto': g.monto, 'activo': g.activo}
    ];
    final fActividades = [for (final a in actividades) _actividadAMapa(a)];
    final fGastos = [
      for (final g in gastos)
        {
          'id': g.id,
          'concepto': g.concepto,
          'monto': g.monto,
          'categoria': g.categoria.name,
          'categoria_personalizada': g.categoriaPersonalizada,
          'fecha': g.fecha.toUtc().toIso8601String(),
          'actividad_id': g.actividadId,
          'es_hormiga': g.esHormiga,
        }
    ];
    final fSemanas = [
      for (final s in historial)
        {
          'inicio': _soloFecha(s.inicio),
          'fin': _soloFecha(s.fin),
          'presupuesto': s.presupuesto,
          'gastado': s.gastado,
          'ahorro': s.ahorro,
          'actividades': [for (final a in s.actividades) _actividadAMapa(a)],
        }
    ];
    final fAhorro = [
      for (final m in movimientosAhorro)
        {
          'id': m.id,
          'monto': m.monto,
          'fecha': m.fecha.toUtc().toIso8601String(),
          'es_retiro': m.esRetiro,
          'nota': m.nota,
        }
    ];
    final fLista = [
      for (final e in lista) {'id': e.id, 'texto': e.texto, 'hecho': e.hecho}
    ];

    try {
      await Nube.guardarPerfil(perfil);
      await Nube.sincronizar('categorias', fCategorias);
      await Nube.sincronizar('gastos_fijos', fFijos);
      await Nube.sincronizar('actividades', fActividades);
      await Nube.sincronizar('gastos', fGastos);
      await Nube.sincronizar('semanas', fSemanas, llave: 'inicio');
      await Nube.sincronizar('movimientos_ahorro', fAhorro);
      await Nube.sincronizar('lista', fLista);
      ultimaSincronizacion = DateTime.now();
      errorNube = null;
    } catch (e) {
      errorNube = e.toString();
      debugPrint('No se pudo guardar en Supabase: $e');
    }
  }

  // ---------------- Sesión ----------------

  /// Crea la cuenta e inicia sesión.
  void registrar(Usuario nuevo) {
    _registrado = nuevo;
    usuario = nuevo;
    _cargarListaInicial();
    notifyListeners();
  }

  /// Devuelve true si las credenciales coinciden con la cuenta registrada.
  bool iniciarSesion(String correo, String contrasena) {
    final u = _registrado;
    if (u == null) return false;
    if (u.correo.toLowerCase() == correo.trim().toLowerCase() &&
        u.contrasena == contrasena) {
      usuario = u;
      notifyListeners();
      return true;
    }
    return false;
  }

  bool get hayCuenta => _registrado != null;

  void cerrarSesion() {
    usuario = null;
    notifyListeners();
  }

  // ---------------- Presupuesto y gastos ----------------

  void definirPresupuesto(double monto) {
    presupuestoSemanal = monto;
    notifyListeners();
  }

  double get totalGastado => gastos.fold(0.0, (s, g) => s + g.monto);

  List<Gasto> get gastosHormiga => gastos.where((g) => g.esHormiga).toList();

  double get totalHormiga => gastosHormiga.fold(0.0, (s, g) => s + g.monto);

  void configurarRecordatorio(
      {required bool activo, int? hora, int? minuto}) {
    recordatorioActivo = activo;
    if (hora != null) horaRecordatorio = hora;
    if (minuto != null) minutoRecordatorio = minuto;
    notifyListeners();
  }

  double get disponible => presupuestoSemanal - totalGastado;

  double get avancePresupuesto => presupuestoSemanal <= 0
      ? 0
      : (totalGastado / presupuestoSemanal).clamp(0.0, 1.0);

  /// Días que quedan de la semana contando hoy (lunes-domingo).
  int get diasRestantes => 8 - DateTime.now().weekday;

  double get disponiblePorDia =>
      diasRestantes <= 0 ? 0 : disponible / diasRestantes;

  Map<Categoria, double> get gastoPorCategoria {
    final mapa = <Categoria, double>{};
    for (final g in gastos) {
      mapa[g.categoria] = (mapa[g.categoria] ?? 0) + g.monto;
    }
    return mapa;
  }

  Map<String, double> get gastoPorCategoriaNombre {
    final mapa = <String, double>{};
    for (final g in gastos) {
      mapa[g.nombreCategoria] = (mapa[g.nombreCategoria] ?? 0) + g.monto;
    }
    return mapa;
  }

  /// Registra un gasto y lo devuelve (sirve para poder deshacerlo).
  Gasto agregarGasto(String concepto, double monto, Categoria categoria,
      {String? categoriaPersonalizada,
      int? actividadId,
      bool esHormiga = false}) {
    final gasto = Gasto(
      id: _nuevoId(),
      concepto: concepto,
      monto: monto,
      categoria: categoria,
      fecha: DateTime.now(),
      categoriaPersonalizada: categoriaPersonalizada,
      actividadId: actividadId,
      esHormiga: esHormiga,
    );
    gastos.insert(0, gasto);
    notifyListeners();
    return gasto;
  }

  void eliminarGasto(int id) {
    gastos.removeWhere((g) => g.id == id);
    notifyListeners();
  }

  /// Vuelve a poner un gasto eliminado (botón «Deshacer»).
  void restaurarGasto(Gasto gasto) {
    if (gastos.any((g) => g.id == gasto.id)) return;
    gastos.add(gasto);
    gastos.sort((a, b) => b.fecha.compareTo(a.fecha));
    notifyListeners();
  }

  // ---------------- Actividades ----------------

  double get costoActividadesPendientes =>
      actividades.where((a) => !a.realizada).fold(0.0, (s, a) => s + a.costo);

  void agregarActividad(String nombre, int dia, double costo,
      {Categoria categoria = Categoria.otro, String? categoriaPersonalizada}) {
    actividades.add(
      Actividad(
          id: _nuevoId(),
          nombre: nombre,
          dia: dia,
          costo: costo,
          categoria: categoria,
          categoriaPersonalizada: categoriaPersonalizada),
    );
    actividades.sort((a, b) => a.dia.compareTo(b.dia));
    notifyListeners();
  }

  void alternarActividad(int id) {
    final a = actividades.firstWhere((x) => x.id == id);
    a.estado =
        a.realizada ? EstadoActividad.pendiente : EstadoActividad.realizada;
    notifyListeners();
  }

  void registrarActividadRealizada(Actividad actividad, double montoReal,
      {required bool esHormiga,
      Categoria? categoria,
      String? categoriaPersonalizada,
      bool cambiarCategoria = false}) {
    gastos.removeWhere((g) => g.actividadId == actividad.id);
    if (cambiarCategoria) {
      actividad.categoria = categoria ?? Categoria.otro;
      actividad.categoriaPersonalizada = categoriaPersonalizada;
    }
    actividad.estado = EstadoActividad.realizada;
    actividad.montoReal = montoReal;
    actividad.esHormiga = esHormiga;
    gastos.insert(
      0,
      Gasto(
        id: _nuevoId(),
        concepto: actividad.nombre,
        monto: montoReal,
        categoria: actividad.categoria,
        categoriaPersonalizada: actividad.categoriaPersonalizada,
        fecha: DateTime.now(),
        actividadId: actividad.id,
        esHormiga: esHormiga,
      ),
    );
    notifyListeners();
  }

  void marcarActividadPendiente(Actividad actividad) {
    gastos.removeWhere((g) => g.actividadId == actividad.id);
    actividad.estado = EstadoActividad.pendiente;
    actividad.montoReal = null;
    notifyListeners();
  }

  void actualizarActividad(Actividad a,
      {required String nombre,
      required int dia,
      required double costo,
      required Categoria categoria,
      String? categoriaPersonalizada,
      required EstadoActividad estado,
      double? montoReal,
      required bool esHormiga}) {
    a.nombre = nombre;
    a.dia = dia;
    a.costo = costo;
    a.categoria = categoria;
    a.categoriaPersonalizada = categoriaPersonalizada;
    a.estado = estado;
    a.montoReal = montoReal;
    a.esHormiga = esHormiga;
    gastos.removeWhere((g) => g.actividadId == a.id);
    if (estado == EstadoActividad.realizada && montoReal != null) {
      gastos.insert(
          0,
          Gasto(
              id: _nuevoId(),
              concepto: nombre,
              monto: montoReal,
              categoria: categoria,
              categoriaPersonalizada: categoriaPersonalizada,
              fecha: DateTime.now(),
              actividadId: a.id,
              esHormiga: esHormiga));
    }
    notifyListeners();
  }

  void eliminarActividad(int id) {
    actividades.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  /// Vuelve a poner una actividad eliminada (botón «Deshacer»).
  void restaurarActividad(Actividad actividad) {
    if (actividades.any((a) => a.id == actividad.id)) return;
    actividades.add(actividad);
    actividades.sort((a, b) => a.dia.compareTo(b.dia));
    notifyListeners();
  }

  // ---------------- Meta de ahorro (opcional) ----------------

  void guardarMeta(String nombre, double objetivo) {
    final actual = meta;
    if (actual == null) {
      // Meta nueva: empieza en cero, sin aportaciones ni retiros anteriores.
      meta = MetaAhorro(nombre: nombre, objetivo: objetivo);
      movimientosAhorro.clear();
    } else {
      actual.nombre = nombre;
      actual.objetivo = objetivo;
    }
    notifyListeners();
  }

  void abonarMeta(double monto) {
    final m = meta;
    if (m == null) return;
    m.ahorrado += monto;
    notifyListeners();
  }

  /// Quita la meta y borra todas sus aportaciones y retiros
  /// (también se borran en Supabase al sincronizar).
  void eliminarMeta() {
    meta = null;
    movimientosAhorro.clear();
    notifyListeners();
  }

  void agregarMovimientoAhorro(double monto, bool esRetiro, String nota) {
    movimientosAhorro.insert(
        0,
        MovimientoAhorro(
            id: _nuevoId(),
            monto: monto,
            fecha: DateTime.now(),
            esRetiro: esRetiro,
            nota: nota));
    final m = meta;
    if (m != null) {
      m.ahorrado = (m.ahorrado + (esRetiro ? -monto : monto))
          .clamp(0.0, double.infinity);
    }
    notifyListeners();
  }

  void guardarGastoFijo(String nombre, double monto, [GastoFijo? actual]) {
    if (actual == null) {
      gastosFijos.add(GastoFijo(id: _nuevoId(), nombre: nombre, monto: monto));
    } else {
      actual.nombre = nombre;
      actual.monto = monto;
    }
    notifyListeners();
  }

  void alternarGastoFijo(GastoFijo gasto) {
    gasto.activo = !gasto.activo;
    notifyListeners();
  }

  double get totalGastosFijos =>
      gastosFijos.where((g) => g.activo).fold(0, (s, g) => s + g.monto);

  void guardarCategoria(String nombre, [CategoriaPersonalizada? actual]) {
    if (actual == null) {
      categorias.add(CategoriaPersonalizada(id: _nuevoId(), nombre: nombre));
    } else {
      actual.nombre = nombre;
    }
    notifyListeners();
  }

  void alternarCategoria(CategoriaPersonalizada c) {
    c.activa = !c.activa;
    notifyListeners();
  }

  /// Suma días sin depender del horario de verano (siempre a medianoche).
  static DateTime _masDias(DateTime d, int dias) =>
      DateTime(d.year, d.month, d.day + dias);

  void cerrarSemana() {
    // Si la semana guardada ya quedó atrás (por ejemplo, se cerró tarde o se
    // cargó una fecha vieja de la nube), se usa la semana de HOY.
    var inicio = DateTime(inicioSemana.year, inicioSemana.month, inicioSemana.day);
    final lunesHoy = _lunesDeHoy();
    if (_masDias(inicio, 6).isBefore(lunesHoy)) inicio = lunesHoy;
    // Que no se repita una semana que ya está en el historial.
    while (historial.any((s) =>
        s.inicio.year == inicio.year &&
        s.inicio.month == inicio.month &&
        s.inicio.day == inicio.day)) {
      inicio = _masDias(inicio, 7);
    }
    final fin = _masDias(inicio, 6);
    historial.insert(
        0,
        SemanaGuardada(
            inicio: inicio,
            fin: fin,
            presupuesto: presupuestoSemanal,
            gastado: totalGastado,
            ahorro: meta?.ahorrado ?? 0,
            actividades: actividades
                .map((a) => Actividad(
                    id: a.id,
                    nombre: a.nombre,
                    dia: a.dia,
                    costo: a.costo,
                    categoria: a.categoria,
                    estado: a.estado,
                    montoReal: a.montoReal,
                    esHormiga: a.esHormiga,
                    categoriaPersonalizada: a.categoriaPersonalizada))
                .toList()));
    historial.sort((a, b) => b.inicio.compareTo(a.inicio));
    gastos.clear();
    actividades.clear();
    presupuestoSemanal = 0;
    final siguiente = _masDias(fin, 1);
    inicioSemana = siguiente.isAfter(lunesHoy) ? siguiente : lunesHoy;
    notifyListeners();
  }

  // ---------------- Lista de control ----------------

  void _cargarListaInicial() {
    if (lista.isNotEmpty) return;
    const base = [
      'Pagar la renta del cuarto',
      'Comprar la despensa de la semana',
      'Separar el pasaje de ida y vuelta a casa',
      'Revisar el saldo de la tarjeta de transporte',
      'Anotar los gastos del día',
    ];
    for (final t in base) {
      lista.add(ElementoLista(id: _nuevoId(), texto: t));
    }
  }

  int get pendientesLista => lista.where((e) => !e.hecho).length;

  void agregarElemento(String texto) {
    lista.add(ElementoLista(id: _nuevoId(), texto: texto));
    notifyListeners();
  }

  void alternarElemento(int id) {
    final e = lista.firstWhere((x) => x.id == id);
    e.hecho = !e.hecho;
    notifyListeners();
  }

  void eliminarElemento(int id) {
    lista.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void reiniciarLista() {
    for (final e in lista) {
      e.hecho = false;
    }
    notifyListeners();
  }
}

/// Instancia única usada por todas las pantallas.
final AppState estado = AppState();
