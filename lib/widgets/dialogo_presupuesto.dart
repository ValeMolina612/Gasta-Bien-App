import 'package:flutter/material.dart';

import '../app_state.dart';
import 'comunes.dart';

/// Abre el diálogo para cambiar el presupuesto semanal.
///
/// El diálogo es dueño de su TextEditingController y lo libera en su propio
/// dispose(). Además se espera a que termine la animación de cierre antes de
/// actualizar el estado: antes se liberaba el controlador y se cambiaba el
/// presupuesto mientras el campo de texto seguía en pantalla, y eso causaba
/// la pantalla roja «'_dependents.isEmpty': is not true».
Future<void> editarPresupuesto(BuildContext context) async {
  final nuevo = await showDialog<double>(
    context: context,
    builder: (_) => DialogoPresupuesto(montoInicial: estado.presupuestoSemanal),
  );
  if (nuevo == null) return;
  await Future<void>.delayed(const Duration(milliseconds: 300));
  estado.definirPresupuesto(nuevo);
}

class DialogoPresupuesto extends StatefulWidget {
  const DialogoPresupuesto({super.key, required this.montoInicial});

  final double montoInicial;

  @override
  State<DialogoPresupuesto> createState() => _DialogoPresupuestoState();
}

class _DialogoPresupuestoState extends State<DialogoPresupuesto> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controlador = TextEditingController(
    text: widget.montoInicial > 0 ? widget.montoInicial.toStringAsFixed(2) : '',
  );

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    Navigator.pop(context, parsearMonto(_controlador.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Presupuesto semanal'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controlador,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: soloMonto,
          decoration: const InputDecoration(prefixText: '\$ '),
          validator: validarMonto,
          onFieldSubmitted: (_) => _guardar(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.pop(context);
          },
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
