import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

/// Conexión con Supabase (autenticación y tablas).
///
/// Si no hay URL/clave configuradas, [activa] es false y la app funciona
/// solo en memoria, igual que antes.
class Nube {
  Nube._();

  /// True cuando Supabase se inicializó correctamente.
  static bool activa = false;

  static bool get configurado =>
      !SupabaseConfig.url.contains('PEGA_AQUI') &&
      !SupabaseConfig.anonKey.contains('PEGA_AQUI');

  static Future<void> iniciar() async {
    if (!configurado) {
      debugPrint('Supabase sin configurar: la app usará solo memoria.');
      return;
    }
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.anonKey,
      );
      activa = true;
    } catch (e) {
      debugPrint('No se pudo iniciar Supabase: $e');
    }
  }

  static SupabaseClient get _db => Supabase.instance.client;

  /// Id del usuario con sesión abierta (null si no hay).
  static String? get usuarioId => activa ? _db.auth.currentUser?.id : null;

  static bool get haySesion => usuarioId != null;

  static String? get correo => activa ? _db.auth.currentUser?.email : null;

  static String? metadato(String clave) {
    if (!activa) return null;
    final valor = _db.auth.currentUser?.userMetadata?[clave];
    return valor?.toString();
  }

  // ---------------- Autenticación ----------------

  /// Crea la cuenta. Devuelve null si todo salió bien o el mensaje de error.
  static Future<String?> registrar({
    required String correo,
    required String contrasena,
    required String nombre,
    required String municipio,
  }) async {
    try {
      final r = await _db.auth.signUp(
        email: correo,
        password: contrasena,
        data: {'nombre': nombre, 'municipio': municipio},
      );
      if (r.session == null) {
        return 'Tu cuenta se creó, pero Supabase pide confirmar el correo. '
            'Revisa tu bandeja (y spam) o desactiva "Confirm email" en Supabase.';
      }
      return null;
    } on AuthException catch (e) {
      return _traducir(e.message);
    } catch (_) {
      return 'No se pudo conectar. Revisa tu internet.';
    }
  }

  /// Inicia sesión. Devuelve null si todo salió bien o el mensaje de error.
  static Future<String?> iniciarSesion(String correo, String contrasena) async {
    try {
      await _db.auth.signInWithPassword(email: correo, password: contrasena);
      return null;
    } on AuthException catch (e) {
      return _traducir(e.message);
    } catch (_) {
      return 'No se pudo conectar. Revisa tu internet.';
    }
  }

  static Future<void> cerrarSesion() async {
    try {
      await _db.auth.signOut();
    } catch (e) {
      debugPrint('No se pudo cerrar la sesión en Supabase: $e');
    }
  }

  static String _traducir(String mensaje) {
    final m = mensaje.toLowerCase();
    if (m.contains('invalid login')) return 'Correo o contraseña incorrectos';
    if (m.contains('already registered') || m.contains('already been')) {
      return 'Ese correo ya tiene una cuenta. Inicia sesión.';
    }
    if (m.contains('rate limit') || m.contains('too many')) {
      return 'Demasiados intentos. Espera unos minutos e intenta de nuevo.';
    }
    if (m.contains('email not confirmed')) {
      return 'Falta confirmar tu correo. Revisa tu bandeja de entrada.';
    }
    if (m.contains('invalid') && m.contains('email')) {
      return 'Ese correo no es válido.';
    }
    if (m.contains('password')) {
      // Se muestra también el mensaje original para saber qué regla falla.
      return 'La contraseña no cumple los requisitos de Supabase ($mensaje).';
    }
    return mensaje;
  }

  // ---------------- Tablas ----------------

  /// Lee todas las filas del usuario en [tabla].
  static Future<List<Map<String, dynamic>>> leer(String tabla) async {
    final r = await _db.from(tabla).select().eq('user_id', usuarioId!);
    return List<Map<String, dynamic>>.from(r);
  }

  static Future<Map<String, dynamic>?> leerPerfil() async {
    return await _db
        .from('perfiles')
        .select()
        .eq('user_id', usuarioId!)
        .maybeSingle();
  }

  static Future<void> guardarPerfil(Map<String, dynamic> datos) async {
    final uid = usuarioId;
    if (uid == null) return;
    await _db
        .from('perfiles')
        .upsert({...datos, 'user_id': uid}, onConflict: 'user_id');
  }

  /// Deja la tabla igual que [filas]: guarda/actualiza las que hay y borra
  /// las que ya no existen. [llave] es la columna que identifica cada fila
  /// (junto con user_id).
  static Future<void> sincronizar(
    String tabla,
    List<Map<String, dynamic>> filas, {
    String llave = 'id',
  }) async {
    final uid = usuarioId;
    if (uid == null) return;

    if (filas.isNotEmpty) {
      await _db.from(tabla).upsert(
        [
          for (final f in filas) {...f, 'user_id': uid}
        ],
        onConflict: 'user_id,$llave',
      );
      final lista = filas.map((f) => '"${f[llave]}"').join(',');
      await _db
          .from(tabla)
          .delete()
          .eq('user_id', uid)
          .not(llave, 'in', '($lista)');
    } else {
      await _db.from(tabla).delete().eq('user_id', uid);
    }
  }
}
