import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../preferencias.dart';
import '../theme.dart';
import '../widgets/comunes.dart';

IconData iconoCategoria(Categoria c) {
  switch (c) {
    case Categoria.comida:
      return Icons.restaurant;
    case Categoria.transporte:
      return Icons.directions_bus;
    case Categoria.renta:
      return Icons.home_work_outlined;
    case Categoria.escuela:
      return Icons.school_outlined;
    case Categoria.ocio:
      return Icons.sports_esports_outlined;
    case Categoria.otro:
      return Icons.category_outlined;
  }
}

/// Registro de gastos de la semana.
class ExpensesTab extends StatelessWidget {
  const ExpensesTab({super.key});

  Future<void> _nuevoGasto(BuildContext context) =>
      mostrarFormularioGasto(context);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab_gastos',
            onPressed: () => _nuevoGasto(context),
            backgroundColor: Paleta.azulOscuro,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('Nuevo gasto'),
          ),
          body: estado.gastos.isEmpty
              ? const EstadoVacio(
                  icono: Icons.receipt_long_outlined,
                  texto:
                      'Aún no registras gastos esta semana.\n¡Toca «Nuevo gasto» para empezar!',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: estado.gastos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final g = estado.gastos[i];
                    return Dismissible(
                      key: ValueKey(g.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Paleta.rojo,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        estado.eliminarGasto(g.id);
                        mostrarMensaje(context, 'Gasto eliminado',
                            accion: 'Deshacer',
                            alPresionar: () => estado.restaurarGasto(g));
                      },
                      child: Tarjeta(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  Paleta.azulClaro.withOpacity(0.4),
                              child: Icon(iconoCategoria(g.categoria),
                                  color: Paleta.azulTexto),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(g.concepto,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  Text(
                                    '${g.nombreCategoria} · ${formatoFechaHora(g.fecha)}${g.esHormiga ? ' · Hormiga' : ''}',
                                    style: TextStyle(
                                        color: colorSuave(context),
                                        fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '-${pesos(g.monto)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Paleta.rojo),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

/// Abre el formulario para registrar un gasto nuevo.
Future<void> mostrarFormularioGasto(BuildContext context,
    {bool esHormiga = false}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _FormularioGasto(esHormigaInicial: esHormiga),
  );
}

class _FormularioGasto extends StatefulWidget {
  const _FormularioGasto({this.esHormigaInicial = false});

  final bool esHormigaInicial;

  @override
  State<_FormularioGasto> createState() => _FormularioGastoState();
}

class _FormularioGastoState extends State<_FormularioGasto> {
  final _formKey = GlobalKey<FormState>();
  final _concepto = TextEditingController();
  final _monto = TextEditingController();
  Categoria _categoria = Categoria.comida;
  String? _categoriaPersonalizada;
  late bool _esHormiga = widget.esHormigaInicial;
  bool _guardarComoFrecuente = false;

  @override
  void dispose() {
    _concepto.dispose();
    _monto.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    final monto = parsearMonto(_monto.text)!;
    // El concepto es opcional: si va vacío se usa el nombre de la categoría.
    final concepto = _concepto.text.trim().isEmpty
        ? (_categoriaPersonalizada ?? _categoria.nombre)
        : _concepto.text.trim();
    if (_guardarComoFrecuente) {
      preferencias.agregarAtajo(Atajo(
        concepto: concepto,
        monto: monto,
        categoria: _categoria,
        categoriaPersonalizada: _categoriaPersonalizada,
      ));
    }
    final gasto = estado.agregarGasto(
      concepto,
      monto,
      _categoria,
      categoriaPersonalizada: _categoriaPersonalizada,
      esHormiga: _esHormiga,
    );
    mostrarMensaje(context, 'Gasto guardado: $concepto ${pesos(monto)}',
        accion: 'Deshacer', alPresionar: () => estado.eliminarGasto(gasto.id));
    Navigator.pop(context);
  }

  /// Registra un gasto frecuente con un solo toque.
  void _usarAtajo(Atajo atajo) {
    final gasto = estado.agregarGasto(
      atajo.concepto,
      atajo.monto,
      atajo.categoria,
      categoriaPersonalizada: atajo.categoriaPersonalizada,
      esHormiga: _esHormiga,
    );
    mostrarMensaje(
        context, 'Registrado: ${atajo.concepto} ${pesos(atajo.monto)}',
        accion: 'Deshacer', alPresionar: () => estado.eliminarGasto(gasto.id));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final atajos = preferencias.atajos;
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
            const Text('Nuevo gasto',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            if (atajos.isNotEmpty) ...[
              const Text('Gastos frecuentes · un toque y listo',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final a in atajos)
                    InputChip(
                      avatar: Icon(iconoCategoria(a.categoria), size: 18),
                      label: Text('${a.concepto} ${pesos(a.monto)}'),
                      onPressed: () => _usarAtajo(a),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () =>
                          setState(() => preferencias.quitarAtajo(a)),
                    ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            TextFormField(
              controller: _monto,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: soloMonto,
              decoration: decoracionCampo('Monto',
                      icono: Icons.attach_money, prefijo: '\$ ')
                  .copyWith(fillColor: colorCampo(context)),
              validator: validarMonto,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _concepto,
              textCapitalization: TextCapitalization.sentences,
              decoration: decoracionCampo('Concepto (opcional)',
                      icono: Icons.edit_outlined)
                  .copyWith(fillColor: colorCampo(context)),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final c in Categoria.values)
                  ChoiceChip(
                    label: Text(c.nombre),
                    selected:
                        _categoriaPersonalizada == null && _categoria == c,
                    onSelected: (_) => setState(() {
                      _categoria = c;
                      _categoriaPersonalizada = null;
                    }),
                  ),
                for (final c in estado.categorias.where((x) => x.activa))
                  ChoiceChip(
                    label: Text(c.nombre),
                    selected: _categoriaPersonalizada == c.nombre,
                    onSelected: (_) => setState(() {
                      _categoria = Categoria.otro;
                      _categoriaPersonalizada = c.nombre;
                    }),
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _esHormiga,
              onChanged: (value) => setState(() => _esHormiga = value),
              title: const Text('Registrar como gasto hormiga'),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _guardarComoFrecuente,
              onChanged: (v) =>
                  setState(() => _guardarComoFrecuente = v ?? false),
              title: const Text('Guardar como gasto frecuente'),
              subtitle: const Text('Aparecerá arriba para anotarlo con un toque'),
              secondary: const Icon(Icons.star_outline),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _guardar,
                child: const Text('Guardar gasto'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
