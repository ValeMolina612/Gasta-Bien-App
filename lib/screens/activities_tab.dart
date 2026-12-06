import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/comunes.dart';

/// Planificación de actividades de la semana con su costo estimado.
class ActivitiesTab extends StatelessWidget {
  const ActivitiesTab({super.key});

  Future<void> _nueva(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const FormularioActividad(),
    );
  }

  Future<void> _cambiarEstado(
      BuildContext context, Actividad actividad, bool realizada) async {
    if (!realizada) {
      estado.marcarActividadPendiente(actividad);
      return;
    }
    final monto = TextEditingController(
        text: (actividad.montoReal ?? actividad.costo).toStringAsFixed(2));
    final formKey = GlobalKey<FormState>();
    var hormiga = actividad.esHormiga;
    var categoriaValor = _valorCategoria(actividad);
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          title: const Text('¿Sí se gastó?'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    '¿Sí gastaste en “${actividad.nombre}”? Confirma o corrige cuánto fue y se descontará de tu dinero disponible.',
                    style: const TextStyle(height: 1.35)),
                const SizedBox(height: 14),
                TextFormField(
                  controller: monto,
                  autofocus: true,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: soloMonto,
                  decoration: decoracionCampo('Monto gastado',
                          icono: Icons.attach_money)
                      .copyWith(
                          fillColor: colorCampo(context, claro: Colors.white)),
                  validator: validarMonto,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: categoriaValor,
                  isExpanded: true,
                  decoration: decoracionCampo('Categoría',
                          icono: Icons.category_outlined)
                      .copyWith(
                          fillColor: colorCampo(context, claro: Colors.white)),
                  items: [
                    for (final c in Categoria.values)
                      DropdownMenuItem(value: c.name, child: Text(c.nombre)),
                    for (final c in estado.categorias.where((x) => x.activa))
                      DropdownMenuItem(
                          value: 'custom:${c.id}', child: Text(c.nombre)),
                  ],
                  onChanged: (v) =>
                      setDialogState(() => categoriaValor = v ?? categoriaValor),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: hormiga,
                  onChanged: (value) =>
                      setDialogState(() => hormiga = value ?? false),
                  title: const Text('Es un gasto hormiga'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('No se gastó')),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Sí, registrar'),
            ),
          ],
        ),
      ),
    );
    // Se espera a que termine la animación del diálogo antes de actualizar
    // el estado y liberar el controlador.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (confirmado == true) {
      final elegida = _categoriaDesdeValor(categoriaValor);
      estado.registrarActividadRealizada(
        actividad,
        parsearMonto(monto.text)!,
        esHormiga: hormiga,
        categoria: elegida.$1,
        categoriaPersonalizada: elegida.$2,
        cambiarCategoria: true,
      );
    }
    monto.dispose();
  }

  /// Valor del desplegable que corresponde a la categoría de la actividad.
  String _valorCategoria(Actividad a) {
    final personalizada = a.categoriaPersonalizada;
    if (personalizada != null) {
      for (final c in estado.categorias.where((x) => x.activa)) {
        if (c.nombre == personalizada) return 'custom:${c.id}';
      }
    }
    return a.categoria.name;
  }

  /// Convierte el valor del desplegable en (categoría, personalizada).
  (Categoria, String?) _categoriaDesdeValor(String valor) {
    if (valor.startsWith('custom:')) {
      final id = int.parse(valor.substring(7));
      final c = estado.categorias.firstWhere((x) => x.id == id);
      return (Categoria.otro, c.nombre);
    }
    return (Categoria.values.firstWhere((c) => c.name == valor), null);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final porDia = <int, List<Actividad>>{};
        for (final a in estado.actividades) {
          porDia.putIfAbsent(a.dia, () => []).add(a);
        }
        final dias = porDia.keys.toList()..sort();
        final pendiente = estado.costoActividadesPendientes;
        final alcanza = pendiente <= estado.disponible;

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab_actividades',
            onPressed: () => _nueva(context),
            backgroundColor: Paleta.azulOscuro,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('Nueva actividad'),
          ),
          body: estado.actividades.isEmpty
              ? const EstadoVacio(
                  icono: Icons.event_note_outlined,
                  texto:
                      'Aún no planeas actividades.\nAgrega tus salidas, comidas fuera o pasajes y mira si te alcanza.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    Tarjeta(
                      child: Row(
                        children: [
                          Icon(
                            alcanza
                                ? Icons.check_circle_outline
                                : Icons.warning_amber_rounded,
                            color: alcanza ? Paleta.verde : Paleta.ambar,
                            size: 30,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              alcanza
                                  ? 'Pendiente por gastar: ${pesos(pendiente)}. Tu saldo es ${pesos(estado.disponible)}.'
                                  : 'Pendiente por gastar: ${pesos(pendiente)}. Te faltan ${pesos(pendiente - estado.disponible)}.',
                              style: const TextStyle(height: 1.35),
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (final d in dias) ...[
                      const SizedBox(height: 18),
                      Text(diasSemana[d - 1],
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      for (final a in porDia[d]!)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Dismissible(
                            key: ValueKey(a.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: Paleta.rojo,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child:
                                  const Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (_) {
                              estado.eliminarActividad(a.id);
                              mostrarMensaje(context, 'Actividad eliminada',
                                  accion: 'Deshacer',
                                  alPresionar: () =>
                                      estado.restaurarActividad(a));
                            },
                            child: Tarjeta(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 4),
                              child: CheckboxListTile(
                                value: a.realizada,
                                onChanged: (value) =>
                                    _cambiarEstado(context, a, value ?? false),
                                secondary: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Botón visible para borrar la actividad
                                    // (también se puede deslizar a la izquierda).
                                    IconButton(
                                      tooltip: 'Borrar actividad',
                                      icon: const Icon(Icons.delete_outline,
                                          color: Paleta.rojo),
                                      onPressed: () {
                                        estado.eliminarActividad(a.id);
                                        mostrarMensaje(
                                            context, 'Actividad eliminada',
                                            accion: 'Deshacer',
                                            alPresionar: () =>
                                                estado.restaurarActividad(a));
                                      },
                                    ),
                                    IconButton(
                                        tooltip: 'Editar actividad',
                                        icon: const Icon(Icons.chevron_right),
                                        onPressed: () =>
                                            showModalBottomSheet<void>(
                                                context: context,
                                                isScrollControlled: true,
                                                showDragHandle: true,
                                                builder: (_) =>
                                                    FormularioActividad(
                                                        actividad: a))),
                                  ],
                                ),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                title: Text(
                                  a.nombre,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    decoration: a.realizada
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: a.realizada
                                        ? colorApagado(context)
                                        : null,
                                  ),
                                ),
                                subtitle: Text(
                                  a.realizada && a.montoReal != null
                                      ? '${a.nombreCategoria} · Gastado ${pesos(a.montoReal!)}'
                                      : a.costo > 0
                                          ? '${a.nombreCategoria} · Estimado ${pesos(a.costo)}'
                                          : 'Sin costo',
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
        );
      },
    );
  }
}

class FormularioActividad extends StatefulWidget {
  const FormularioActividad({super.key, this.actividad});
  final Actividad? actividad;

  @override
  State<FormularioActividad> createState() => _FormularioActividadState();
}

class _FormularioActividadState extends State<FormularioActividad> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _costo = TextEditingController();
  int _dia = DateTime.now().weekday;
  Categoria _categoria = Categoria.otro;
  String? _categoriaPersonalizada;
  EstadoActividad _estado = EstadoActividad.pendiente;
  final _real = TextEditingController();
  bool _hormiga = false;

  String get _categoriaSeleccionada {
    final personalizada = _categoriaPersonalizada;
    if (personalizada == null) return _categoria.name;
    for (final c in estado.categorias) {
      if (c.nombre == personalizada) return 'custom:${c.id}';
    }
    return Categoria.otro.name;
  }

  @override
  void initState() {
    super.initState();
    final a = widget.actividad;
    if (a != null) {
      _nombre.text = a.nombre;
      _costo.text = a.costo.toStringAsFixed(2);
      _dia = a.dia;
      _categoria = a.categoria;
      _categoriaPersonalizada = a.categoriaPersonalizada;
      _estado = a.estado;
      _real.text = a.montoReal?.toStringAsFixed(2) ?? '';
      _hormiga = a.esHormiga;
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _costo.dispose();
    _real.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    final a = widget.actividad;
    if (a == null)
      estado.agregarActividad(
          _nombre.text.trim(), _dia, parsearMonto(_costo.text) ?? 0,
          categoria: _categoria,
          categoriaPersonalizada: _categoriaPersonalizada);
    else
      estado.actualizarActividad(a,
          nombre: _nombre.text.trim(),
          dia: _dia,
          costo: parsearMonto(_costo.text) ?? 0,
          categoria: _categoria,
          categoriaPersonalizada: _categoriaPersonalizada,
          estado: _estado,
          montoReal: parsearMonto(_real.text) ??
              (_estado == EstadoActividad.realizada
                  ? parsearMonto(_costo.text)
                  : null),
          esHormiga: _hormiga);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                widget.actividad == null
                    ? 'Nueva actividad'
                    : 'Detalle de actividad',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.sentences,
              decoration:
                  decoracionCampo('Actividad', icono: Icons.event_outlined)
                      .copyWith(fillColor: colorCampo(context)),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Escribe la actividad'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _dia,
              isExpanded: true,
              decoration:
                  decoracionCampo('Día', icono: Icons.calendar_today_outlined)
                      .copyWith(fillColor: colorCampo(context)),
              items: [
                for (var i = 1; i <= 7; i++)
                  DropdownMenuItem(value: i, child: Text(diasSemana[i - 1])),
              ],
              onChanged: (v) => setState(() => _dia = v ?? _dia),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
                value: _categoriaSeleccionada,
                isExpanded: true,
                decoration:
                    decoracionCampo('Categoría', icono: Icons.category_outlined)
                        .copyWith(fillColor: colorCampo(context)),
                items: [
                  for (final c in Categoria.values)
                    DropdownMenuItem(value: c.name, child: Text(c.nombre)),
                  for (final c in estado.categorias.where((x) => x.activa))
                    DropdownMenuItem(
                        value: 'custom:${c.id}', child: Text(c.nombre)),
                ],
                onChanged: (v) => setState(() {
                      if (v == null) return;
                      if (v.startsWith('custom:')) {
                        final id = int.parse(v.substring(7));
                        _categoria = Categoria.otro;
                        _categoriaPersonalizada = estado.categorias
                            .firstWhere((c) => c.id == id)
                            .nombre;
                      } else {
                        _categoria =
                            Categoria.values.firstWhere((c) => c.name == v);
                        _categoriaPersonalizada = null;
                      }
                    })),
            const SizedBox(height: 12),
            TextFormField(
              controller: _costo,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: soloMonto,
              decoration: decoracionCampo('Costo estimado (opcional)',
                      icono: Icons.attach_money, prefijo: '\$ ')
                  .copyWith(fillColor: colorCampo(context)),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                return parsearMonto(v) == null ? 'Monto no válido' : null;
              },
            ),
            if (widget.actividad != null) ...[
              const SizedBox(height: 12),
              TextFormField(
                  controller: _real,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: soloMonto,
                  decoration: decoracionCampo('Monto real',
                          icono: Icons.receipt_long, prefijo: '\$ ')
                      .copyWith(fillColor: colorCampo(context))),
              const SizedBox(height: 12),
              DropdownButtonFormField<EstadoActividad>(
                  value: _estado,
                  isExpanded: true,
                  decoration: decoracionCampo('Estado', icono: Icons.task_alt)
                      .copyWith(fillColor: colorCampo(context)),
                  items: const [
                    DropdownMenuItem(
                        value: EstadoActividad.pendiente,
                        child: Text('Pendiente')),
                    DropdownMenuItem(
                        value: EstadoActividad.realizada,
                        child: Text('Realizada')),
                    DropdownMenuItem(
                        value: EstadoActividad.omitida, child: Text('Omitida'))
                  ],
                  onChanged: (v) => setState(() => _estado = v ?? _estado)),
              SwitchListTile(
                  value: _hormiga,
                  onChanged: (v) => setState(() => _hormiga = v),
                  title: const Text('Marcar como gasto hormiga'),
                  contentPadding: EdgeInsets.zero),
            ],
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _guardar,
                child: Text(widget.actividad == null
                    ? 'Guardar actividad'
                    : 'Guardar cambios'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
