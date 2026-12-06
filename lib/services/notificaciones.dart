import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Recordatorio diario para que el usuario registre sus gastos.
///
/// Solo funciona en Android e iOS. En cualquier otra plataforma (web,
/// Windows, pruebas) todos los métodos no hacen nada y nunca lanzan error.
class Notificaciones {
  Notificaciones._();
  static final Notificaciones instancia = Notificaciones._();

  static const int _idRecordatorio = 1;
  static const int _idCierreSemana = 2;
  static const int _idAviso = 3;
  static const String _canalId = 'recordatorio_diario';
  static const String _canalNombre = 'Recordatorio diario';
  static const String _canalAvisosId = 'avisos_presupuesto';
  static const String _canalAvisosNombre = 'Avisos del presupuesto';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _listo = false;

  bool get _soportado =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Prepara el plugin y la zona horaria del teléfono.
  Future<void> iniciar() async {
    if (!_soportado || _listo) return;
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(await _zonaLocal());

      const ajustes = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );
      await _plugin.initialize(ajustes);
      _listo = true;
    } catch (e) {
      debugPrint('No se pudo iniciar las notificaciones: $e');
    }
  }

  /// Zona horaria del teléfono. Si no se puede leer, usa un desfase fijo
  /// igual al que tiene el teléfono en este momento.
  Future<tz.Location> _zonaLocal() async {
    try {
      final nombre = await FlutterTimezone.getLocalTimezone();
      return tz.getLocation(nombre);
    } catch (_) {
      final desfase = DateTime.now().timeZoneOffset;
      return tz.Location(
        'local_fija',
        [-8640000000000000],
        [0],
        [tz.TimeZone(desfase.inMilliseconds, isDst: false, abbreviation: 'LOC')],
      );
    }
  }

  /// Pide permiso para mostrar notificaciones. Devuelve true si se concedió.
  Future<bool> pedirPermiso() async {
    if (!_soportado) return false;
    await iniciar();
    if (!_listo) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        return await ios.requestPermissions(
                alert: true, badge: true, sound: true) ??
            false;
      }
    } catch (e) {
      debugPrint('No se pudo pedir permiso de notificaciones: $e');
    }
    return false;
  }

  /// Programa (o reprograma) el aviso que se repite todos los días a la
  /// hora indicada y el aviso de los domingos a las 7 PM para revisar el
  /// resumen de la semana.
  Future<void> programarDiario({int hora = 20, int minuto = 0}) async {
    if (!_soportado) return;
    await iniciar();
    if (!_listo) return;
    try {
      await pedirPermiso();

      final ahora = tz.TZDateTime.now(tz.local);
      var cuando = tz.TZDateTime(
          tz.local, ahora.year, ahora.month, ahora.day, hora, minuto);
      if (!cuando.isAfter(ahora)) {
        cuando = cuando.add(const Duration(days: 1));
      }

      await _plugin.zonedSchedule(
        _idRecordatorio,
        'Gasta Bien',
        '¿Ya anotaste tus gastos de hoy? Registra tus datos para llevar tu semana bajo control.',
        cuando,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _canalId,
            _canalNombre,
            channelDescription:
                'Te recuerda cada día registrar tus gastos y actividades.',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );

      // Próximo domingo a las 7:00 PM.
      var domingo =
          tz.TZDateTime(tz.local, ahora.year, ahora.month, ahora.day, 19, 0);
      while (domingo.weekday != DateTime.sunday || !domingo.isAfter(ahora)) {
        domingo = domingo.add(const Duration(days: 1));
      }
      await _plugin.zonedSchedule(
        _idCierreSemana,
        'Tu semana en resumen',
        'Mira cuánto ahorraste esta semana y prepárate para la siguiente.',
        domingo,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _canalId,
            _canalNombre,
            channelDescription:
                'Te recuerda cada día registrar tus gastos y actividades.',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    } catch (e) {
      debugPrint('No se pudo programar el recordatorio: $e');
    }
  }

  /// Muestra un aviso en este momento (por ejemplo, «Ya usaste el 80 %»).
  Future<void> mostrarAhora(String titulo, String cuerpo) async {
    if (!_soportado) return;
    await iniciar();
    if (!_listo) return;
    try {
      await _plugin.show(
        _idAviso,
        titulo,
        cuerpo,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _canalAvisosId,
            _canalAvisosNombre,
            channelDescription:
                'Te avisa cuando tu presupuesto de la semana se está acabando.',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint('No se pudo mostrar el aviso: $e');
    }
  }

  /// Quita el recordatorio diario y el del domingo.
  Future<void> cancelar() async {
    if (!_soportado) return;
    await iniciar();
    if (!_listo) return;
    try {
      await _plugin.cancel(_idRecordatorio);
      await _plugin.cancel(_idCierreSemana);
    } catch (e) {
      debugPrint('No se pudo cancelar el recordatorio: $e');
    }
  }
}
