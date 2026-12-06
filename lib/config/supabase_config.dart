/// Datos para conectar la app con tu proyecto de Supabase.
///
/// Se pegan UNA sola vez (el manual te dice dónde copiarlos).
/// Mientras sigan diciendo PEGA_AQUI, la app funciona sin base de datos
/// (los datos solo viven en memoria, como antes).
class SupabaseConfig {
  /// Ejemplo: https://abcdefghijklmno.supabase.co
  static const String url = 'https://aoufyettfhvgmzdidbeo.supabase.co';

  /// Clave pública (publishable key, empieza con sb_publishable_...
  /// o la clave anon, empieza con eyJ...). NUNCA uses la secret/service_role.
  static const String anonKey = 'sb_publishable_WGYDxJbP7NqM_pt4MUw0kw_a-DPoaMA';
}
