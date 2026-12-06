import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../preferencias.dart';
import '../theme.dart';
import '../services/notificaciones.dart';
import '../services/nube.dart';
import '../widgets/comunes.dart';
import 'expenses_tab.dart';
import 'logros_screen.dart';
import 'tour_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
        const Text('Administración',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        _link(context, 'Logros y racha', Icons.emoji_events_outlined,
            const LogrosScreen()),
        _link(context, 'Gastos fijos', Icons.push_pin_outlined,
            const FixedExpensesScreen()),
        _link(context, 'Categorías', Icons.category_outlined,
            const CategoriesScreen()),
        _link(context, 'Historial de semanas', Icons.history,
            const HistoryScreen()),
        _link(context, 'Gastos hormiga', Icons.coffee_outlined,
            const AntExpensesScreen()),
        _link(context, 'Resumen y cierre de semana',
            Icons.event_available_outlined, const CloseWeekScreen()),
        _link(context, 'Perfil y configuración', Icons.manage_accounts_outlined,
            const ProfileScreen()),
      ]);
  Widget _link(BuildContext c, String t, IconData i, Widget page) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Tarjeta(
          padding: EdgeInsets.zero,
          child: ListTile(
              leading: CircleAvatar(
                  backgroundColor: Paleta.azulClaro.withOpacity(.35),
                  child: Icon(i, color: Paleta.azulOscuro)),
              title:
                  Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.push(c, MaterialPageRoute(builder: (_) => page)))));
}

class _Page extends StatelessWidget {
  const _Page(this.title, this.childBuilder);
  final String title;
  final Widget Function() childBuilder;
  @override
  Widget build(BuildContext c) => Scaffold(
      appBar: AppBar(
          title: Text(title),
          backgroundColor: Paleta.azulOscuro,
          foregroundColor: Colors.white),
      body: ListenableBuilder(
          listenable: estado, builder: (_, __) => childBuilder()));
}

class FixedExpensesScreen extends StatelessWidget {
  const FixedExpensesScreen({super.key});
  Future<void> _edit(BuildContext c, [GastoFijo? g]) async {
    final n = TextEditingController(text: g?.nombre);
    final m = TextEditingController(text: g?.monto.toStringAsFixed(2));
    await showDialog(
        context: c,
        builder: (d) => AlertDialog(
                title:
                    Text(g == null ? 'Nuevo gasto fijo' : 'Editar gasto fijo'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: n,
                      decoration: decoracionCampo('Nombre').copyWith(
                          fillColor: colorCampo(d, claro: Colors.white))),
                  const SizedBox(height: 10),
                  TextField(
                      controller: m,
                      inputFormatters: soloMonto,
                      keyboardType: TextInputType.number,
                      decoration: decoracionCampo('Monto', prefijo: '\$ ')
                          .copyWith(
                              fillColor: colorCampo(d, claro: Colors.white)))
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(d),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () {
                        final v = parsearMonto(m.text);
                        if (n.text.trim().isNotEmpty && v != null && v > 0) {
                          estado.guardarGastoFijo(n.text.trim(), v, g);
                          Navigator.pop(d);
                        }
                      },
                      child: const Text('Guardar'))
                ]));
  }

  @override
  Widget build(BuildContext c) => _Page(
      'Gastos fijos',
      () => Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab_gastos_fijos',
              onPressed: () => _edit(c),
              icon: const Icon(Icons.add),
              label: const Text('Agregar')),
          body: estado.gastosFijos.isEmpty
              ? const EstadoVacio(
                  icono: Icons.push_pin_outlined,
                  texto:
                      'Agrega renta, servicios u otros compromisos recurrentes.')
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                  Tarjeta(
                      child: Text(
                          'Total activo: ${pesos(estado.totalGastosFijos)}',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800))),
                  const SizedBox(height: 10),
                  for (final g in estado.gastosFijos)
                    Card(
                        child: ListTile(
                            title: Text(g.nombre),
                            subtitle: Text(pesos(g.monto)),
                            onTap: () => _edit(c, g),
                            trailing: Switch(
                                value: g.activo,
                                onChanged: (_) => estado.alternarGastoFijo(g))))
                ])));
}

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});
  Future<void> _edit(BuildContext c, [CategoriaPersonalizada? x]) async {
    final n = TextEditingController(text: x?.nombre);
    await showDialog(
        context: c,
        builder: (d) => AlertDialog(
                title: Text(x == null ? 'Nueva categoría' : 'Editar categoría'),
                content: TextField(
                    controller: n,
                    decoration: decoracionCampo('Nombre', icono: Icons.category)
                        .copyWith(
                            fillColor: colorCampo(d, claro: Colors.white))),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(d),
                      child: const Text('Cancelar')),
                  FilledButton(
                      onPressed: () {
                        if (n.text.trim().isNotEmpty) {
                          estado.guardarCategoria(n.text.trim(), x);
                          Navigator.pop(d);
                        }
                      },
                      child: const Text('Guardar'))
                ]));
  }

  @override
  Widget build(BuildContext c) => _Page(
      'Categorías',
      () => Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab_categorias',
              onPressed: () => _edit(c),
              icon: const Icon(Icons.add),
              label: const Text('Agregar')),
          body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
            const Text('Predeterminadas',
                style: TextStyle(fontWeight: FontWeight.w800)),
            for (final x in Categoria.values)
              ListTile(
                  leading: const Icon(Icons.label_outline),
                  title: Text(x.nombre)),
            const Divider(),
            const Text('Personalizadas',
                style: TextStyle(fontWeight: FontWeight.w800)),
            if (estado.categorias.isEmpty)
              const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Aún no hay categorías personalizadas.')),
            for (final x in estado.categorias)
              ListTile(
                  title: Text(x.nombre),
                  onTap: () => _edit(c, x),
                  trailing: Switch(
                      value: x.activa,
                      onChanged: (_) => estado.alternarCategoria(x)))
          ])));
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) => _Page(
        'Historial de semanas',
        () => estado.historial.isEmpty
            ? const EstadoVacio(
                icono: Icons.history,
                texto:
                    'Las semanas cerradas aparecerán aquí sin perder sus datos.',
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final s in estado.historial)
                    Card(
                      child: ListTile(
                        title: Text(
                            '${formatoFecha(s.inicio)} - ${formatoFecha(s.fin)}'),
                        subtitle: Text(
                            'Presupuesto ${pesos(s.presupuesto)} · Gastado ${pesos(s.gastado)}\nAhorro ${pesos(s.ahorro)}'),
                        isThreeLine: true,
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Detalle de semana'),
                            content: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Presupuesto: ${pesos(s.presupuesto)}'),
                                  Text('Gastado: ${pesos(s.gastado)}'),
                                  Text('Ahorro: ${pesos(s.ahorro)}'),
                                  const SizedBox(height: 12),
                                  const Text('Actividades',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  for (final a in s.actividades)
                                    Text(
                                        '• ${a.nombre}: ${pesos(a.montoReal ?? a.costo)}'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      );
}

class AntExpensesScreen extends StatelessWidget {
  const AntExpensesScreen({super.key});
  @override
  Widget build(BuildContext c) => _Page('Gastos hormiga', () {
        final list = estado.gastosHormiga;
        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab_hormiga',
              onPressed: () => mostrarFormularioGasto(c, esHormiga: true),
              icon: const Icon(Icons.add),
              label: const Text('Registrar hormiga')),
          body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                Tarjeta(
                    child: Column(children: [
                  const Icon(Icons.coffee, color: Paleta.ambar, size: 38),
                  Text(pesos(estado.totalHormiga),
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w900)),
                  const Text('Acumulado de la semana')
                ])),
                const SizedBox(height: 12),
                if (list.isEmpty)
                  const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text(
                          'Aún no hay gastos hormiga. Regístralos con el botón de abajo, o márcalos al registrar un gasto o al completar una actividad.')),
                for (final a in list)
                  ListTile(
                      title: Text(a.concepto),
                      subtitle: Text(
                          '${a.nombreCategoria} · ${formatoFechaHora(a.fecha)}'),
                      trailing: Text(pesos(a.monto)))
              ]),
        );
      });
}

/// «Tu semana en resumen»: cómo te fue y botón para empezar otra semana.
class CloseWeekScreen extends StatelessWidget {
  const CloseWeekScreen({super.key});

  Widget _dato(BuildContext c, IconData icono, String titulo, String valor,
          {Color? color}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(icono, color: color ?? Paleta.azulOscuro),
          const SizedBox(width: 12),
          Expanded(child: Text(titulo)),
          Text(valor,
              style: TextStyle(fontWeight: FontWeight.w800, color: color)),
        ]),
      );

  @override
  Widget build(BuildContext c) => _Page('Tu semana en resumen', () {
        final presupuesto = estado.presupuestoSemanal;
        final gastado = estado.totalGastado;
        final diferencia = presupuesto - gastado;
        final dentro = diferencia >= 0;
        final categorias = estado.gastoPorCategoriaNombre.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final realizadas =
            estado.actividades.where((a) => a.realizada).length;
        final racha = preferencias.racha;
        return ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: degradadoAzul,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  presupuesto <= 0
                      ? 'Aún no defines tu presupuesto'
                      : dentro
                          ? '¡Te sobraron ${pesos(diferencia)}!'
                          : 'Te pasaste por ${pesos(-diferencia)}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  presupuesto <= 0
                      ? 'Define tu presupuesto para ver tu resumen.'
                      : dentro
                          ? 'Bien hecho: cerraste dentro de tu presupuesto.'
                          : 'No pasa nada, la próxima semana puedes lograrlo.',
                  style: TextStyle(color: Colors.white.withOpacity(0.9)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Tarjeta(
              child: Column(children: [
            _dato(c, Icons.account_balance_wallet_outlined, 'Presupuesto',
                pesos(presupuesto)),
            _dato(c, Icons.receipt_long_outlined, 'Gastado', pesos(gastado),
                color: dentro ? null : Paleta.rojo),
            _dato(
                c,
                Icons.category_outlined,
                categorias.isEmpty
                    ? 'Categoría más cara'
                    : 'Categoría más cara: ${categorias.first.key}',
                categorias.isEmpty ? '—' : pesos(categorias.first.value)),
            _dato(c, Icons.coffee_outlined,
                'Gastos hormiga (${estado.gastosHormiga.length})',
                pesos(estado.totalHormiga),
                color: Paleta.ambar),
            _dato(c, Icons.event_available_outlined, 'Actividades realizadas',
                '$realizadas de ${estado.actividades.length}'),
            _dato(c, Icons.savings_outlined, 'Ahorro en tu meta',
                pesos(estado.meta?.ahorrado ?? 0),
                color: Paleta.verde),
            _dato(c, Icons.local_fire_department, 'Racha de registro',
                racha == 1 ? '1 día' : '$racha días',
                color: Paleta.ambar),
          ])),
          const SizedBox(height: 18),
          FilledButton.icon(
              onPressed: presupuesto <= 0
                  ? null
                  : () => showDialog(
                      context: c,
                      builder: (d) => AlertDialog(
                              title: const Text('¿Cerrar esta semana?'),
                              content: const Text(
                                  'Se guardará en el historial y comenzarás una semana nueva. Después define tu nuevo presupuesto en el Resumen.'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(d),
                                    child: const Text('Cancelar')),
                                FilledButton(
                                    onPressed: () {
                                      estado.cerrarSemana();
                                      Navigator.pop(d);
                                      Navigator.pop(c);
                                    },
                                    child: const Text('Cerrar semana'))
                              ])),
              icon: const Icon(Icons.lock_outline),
              label: const Text('Cerrar e iniciar nueva semana'))
        ]);
      });
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _alternarAvisos(bool activo) async {
    estado.configurarRecordatorio(activo: activo);
    if (activo) {
      await Notificaciones.instancia.programarDiario(
          hora: estado.horaRecordatorio, minuto: estado.minutoRecordatorio);
    } else {
      await Notificaciones.instancia.cancelar();
    }
  }

  Future<void> _elegirHora() async {
    final hora = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(
            hour: estado.horaRecordatorio, minute: estado.minutoRecordatorio));
    if (hora == null) return;
    estado.configurarRecordatorio(
        activo: true, hora: hora.hour, minuto: hora.minute);
    await Notificaciones.instancia
        .programarDiario(hora: hora.hour, minuto: hora.minute);
  }

  @override
  Widget build(BuildContext c) => _Page(
      'Perfil y configuración',
      () => ListView(padding: const EdgeInsets.all(16), children: [
            Tarjeta(
                child: ListTile(
                    leading: const CircleAvatar(
                        radius: 28, child: Icon(Icons.person)),
                    title: Text(estado.usuario?.nombre ?? 'Usuario local',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(estado.usuario?.correo ??
                        'Datos guardados en este dispositivo'))),
            const SizedBox(height: 12),
            const ListTile(
                leading: Icon(Icons.currency_exchange),
                title: Text('Moneda'),
                trailing: Text('MXN')),
            SwitchListTile(
                value: estado.recordatorioActivo,
                onChanged: _alternarAvisos,
                secondary: const Icon(Icons.notifications_outlined),
                title: const Text('Recordatorios'),
                subtitle: const Text('Un aviso diario para registrar tus gastos')),
            ListTile(
                enabled: estado.recordatorioActivo,
                leading: const Icon(Icons.access_time),
                title: const Text('Hora del recordatorio'),
                trailing: Text(TimeOfDay(
                        hour: estado.horaRecordatorio,
                        minute: estado.minutoRecordatorio)
                    .format(c)),
                onTap: estado.recordatorioActivo ? _elegirHora : null),
            const ListTile(
                leading: Icon(Icons.calendar_month),
                title: Text('Inicio de semana'),
                trailing: Text('Lunes')),
            SwitchListTile(
                value: preferencias.modoOscuro,
                onChanged: (v) {
                  preferencias.cambiarModoOscuro(v);
                  setState(() {});
                },
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Modo oscuro')),
            SwitchListTile(
                value: preferencias.letraGrande,
                onChanged: (v) {
                  preferencias.cambiarLetraGrande(v);
                  setState(() {});
                },
                secondary: const Icon(Icons.text_increase),
                title: const Text('Letra más grande')),
            ListTile(
                leading: const Icon(Icons.school_outlined),
                title: const Text('Ver el tutorial otra vez'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                    c,
                    MaterialPageRoute(
                        fullscreenDialog: true,
                        builder: (_) => const TourScreen()))),
            ListTile(
                leading: Icon(
                    !Nube.activa
                        ? Icons.cloud_off_outlined
                        : estado.errorNube != null
                            ? Icons.error_outline
                            : Icons.cloud_done_outlined,
                    color: estado.errorNube != null ? Paleta.rojo : null),
                title: const Text('Base de datos'),
                subtitle: Text(!Nube.activa
                    ? 'Sin configurar: los datos solo viven en memoria.'
                    : estado.errorNube != null
                        ? 'Error al guardar: ${estado.errorNube}'
                        : estado.ultimaSincronizacion != null
                            ? 'Guardado en Supabase · ${formatoFechaHora(estado.ultimaSincronizacion!)}'
                            : 'Conectada a Supabase'),
                trailing: Nube.activa && estado.sesionNube
                    ? TextButton(
                        onPressed: () async {
                          await estado.sincronizarAhora();
                          estado.configurarRecordatorio(
                              activo: estado.recordatorioActivo);
                        },
                        child: const Text('Sincronizar'))
                    : null),
            const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                    'Gasta Bien no solicita ni almacena datos bancarios.',
                    style: TextStyle(color: Colors.grey)))
          ]));
}
