import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme.dart';
import '../widgets/comunes.dart';

/// Meta de ahorro opcional.
class SavingsTab extends StatelessWidget {
  const SavingsTab({super.key});

  Future<void> _editarMeta(BuildContext context) async {
    final meta = estado.meta;
    final nombre = TextEditingController(text: meta?.nombre ?? '');
    final objetivo = TextEditingController(
      text: meta == null ? '' : meta.objetivo.toStringAsFixed(2),
    );
    final formKey = GlobalKey<FormState>();
    final guardar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(meta == null ? 'Nueva meta de ahorro' : 'Editar meta'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nombre,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration:
                    const InputDecoration(labelText: '¿Para qué ahorras?'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ponle un nombre' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: objetivo,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: soloMonto,
                decoration: const InputDecoration(
                    labelText: 'Monto a juntar', prefixText: '\$ '),
                validator: validarMonto,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    // El Future del diálogo puede completarse mientras su animación de
    // salida y el teclado aún se están desmontando. Se espera SIEMPRE (también
    // al cancelar) antes de cambiar el estado y liberar los controladores.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (guardar == true && context.mounted) {
      estado.guardarMeta(nombre.text.trim(), parsearMonto(objetivo.text)!);
    }
    nombre.dispose();
    objetivo.dispose();
  }

  Future<void> _movimiento(BuildContext context, {required bool retiro}) async {
    final monto = TextEditingController();
    final nota = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final guardar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(retiro ? 'Registrar retiro' : 'Agregar ahorro'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
                controller: monto,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: soloMonto,
                decoration: const InputDecoration(
                    labelText: 'Monto', prefixText: '\$ '),
                validator: validarMonto),
            TextFormField(
                controller: nota,
                decoration:
                    const InputDecoration(labelText: 'Nota (opcional)')),
          ]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (guardar == true && context.mounted) {
      estado.agregarMovimientoAhorro(
          parsearMonto(monto.text)!, retiro, nota.text.trim());
    }
    monto.dispose();
    nota.dispose();
  }

  Future<void> _quitar(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Quitar la meta?'),
        content: const Text(
            'Se borra la meta junto con todas sus aportaciones y retiros. Esto no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Quitar'),
          ),
        ],
      ),
    );
    if (confirmar == true) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!context.mounted) return;
      estado.eliminarMeta();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final meta = estado.meta;
        if (meta == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.savings_outlined,
                      size: 72, color: Paleta.azulClaro),
                  const SizedBox(height: 14),
                  Text(
                    'Aún no tienes una meta de ahorro.\nCrea una si quieres apartar dinero para algo en concreto, como un viaje o una laptop.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colorSuave(context), height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => _editarMeta(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Crear meta'),
                  ),
                ],
              ),
            ),
          );
        }

        final completa = meta.avance >= 1;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Tarjeta(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          meta.nombre,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Editar',
                        onPressed: () => _editarMeta(context),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Quitar',
                        onPressed: () => _quitar(context),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    pesos(meta.ahorrado),
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: colorAzulTexto(context),
                    ),
                  ),
                  Text('de ${pesos(meta.objetivo)}',
                      style: TextStyle(color: colorSuave(context))),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: meta.avance,
                      minHeight: 12,
                      backgroundColor: colorCampo(context),
                      valueColor: AlwaysStoppedAnimation(
                        completa ? Paleta.verde : Paleta.azulOscuro,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    completa
                        ? 'Meta cumplida'
                        : '${(meta.avance * 100).toStringAsFixed(0)}% · faltan ${pesos(meta.objetivo - meta.ahorrado)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: completa ? Paleta.verde : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: SizedBox(
                      height: 52,
                      child: FilledButton.icon(
                          onPressed: () => _movimiento(context, retiro: false),
                          icon: const Icon(Icons.add),
                          label: const Text('Aportar')))),
              const SizedBox(width: 10),
              Expanded(
                  child: SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                          onPressed: meta.ahorrado <= 0
                              ? null
                              : () => _movimiento(context, retiro: true),
                          icon: const Icon(Icons.remove),
                          label: const Text('Retirar')))),
            ]),
            const SizedBox(height: 18),
            const Text('Movimientos',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            if (estado.movimientosAhorro.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    const Icon(Icons.savings_outlined,
                        color: Paleta.azulClaro, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                          'Aún no hay aportaciones. Toca «Aportar» para guardar tu primer ahorro.',
                          style: TextStyle(color: colorSuave(context))),
                    ),
                  ],
                ),
              ),
            for (final m in estado.movimientosAhorro)
              ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                      child: Icon(m.esRetiro
                          ? Icons.arrow_downward
                          : Icons.arrow_upward)),
                  title: Text(m.esRetiro ? 'Retiro' : 'Aportación'),
                  subtitle: Text(m.nota.isEmpty
                      ? formatoFecha(m.fecha)
                      : '${formatoFecha(m.fecha)} · ${m.nota}'),
                  trailing: Text('${m.esRetiro ? '-' : '+'}${pesos(m.monto)}',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: m.esRetiro ? Paleta.rojo : Paleta.verde))),
          ],
        );
      },
    );
  }
}
