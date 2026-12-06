import 'package:flutter/material.dart';

/// Paleta tomada del boceto de la pantalla de bienvenida.
class Paleta {
  static const Color azulClaro = Color(0xFFA9C9EE);
  static const Color azulMedio = Color(0xFF5B8FC9);
  static const Color azulOscuro = Color(0xFF2F6DB5);
  static const Color azulTexto = Color(0xFF1F4E8C);
  static const Color fondo = Color(0xFFF3F7FC);
  static const Color verde = Color(0xFF2E9E6B);
  static const Color rojo = Color(0xFFD64545);
  static const Color ambar = Color(0xFFE0A21B);
}

/// Tema claro (el diseño original de la app).
final ThemeData temaClaro = ThemeData(
  useMaterial3: true,
  colorSchemeSeed: Paleta.azulOscuro,
  scaffoldBackgroundColor: Paleta.fondo,
);

/// Tema oscuro con los mismos azules.
final ThemeData temaOscuro = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorSchemeSeed: Paleta.azulOscuro,
  scaffoldBackgroundColor: const Color(0xFF121821),
);

bool esOscuro(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Fondo de las tarjetas: blanco en modo claro, azul muy oscuro en modo oscuro.
Color colorTarjeta(BuildContext context) =>
    esOscuro(context) ? const Color(0xFF1E2633) : Colors.white;

/// Texto secundario (antes Colors.black54).
Color colorSuave(BuildContext context) =>
    esOscuro(context) ? Colors.white60 : Colors.black54;

/// Texto de elementos tachados o terminados (antes Colors.black45).
Color colorApagado(BuildContext context) =>
    esOscuro(context) ? Colors.white38 : Colors.black45;

/// Relleno de los campos de texto dentro de la app.
Color colorCampo(BuildContext context, {Color claro = Paleta.fondo}) =>
    esOscuro(context) ? const Color(0xFF2A3342) : claro;

/// Azul de los montos grandes, legible en ambos modos.
Color colorAzulTexto(BuildContext context) =>
    esOscuro(context) ? Paleta.azulClaro : Paleta.azulTexto;

const LinearGradient degradadoAzul = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Paleta.azulClaro, Paleta.azulMedio, Paleta.azulOscuro],
);

const List<String> _mesesCortos = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

/// Fecha legible en español: 26 nov 2026
String formatoFecha(DateTime f) =>
    '${f.day.toString().padLeft(2, '0')} ${_mesesCortos[f.month - 1]} ${f.year}';

/// Fecha y hora legibles: 26 nov 2026 · 8:35 PM
String formatoFechaHora(DateTime f) {
  final hora12 = f.hour % 12 == 0 ? 12 : f.hour % 12;
  final minutos = f.minute.toString().padLeft(2, '0');
  final sufijo = f.hour < 12 ? 'AM' : 'PM';
  return '${formatoFecha(f)} · $hora12:$minutos $sufijo';
}

/// Fecha como texto 2026-11-28 (sirve de clave para guardar datos por día).
String claveDia(DateTime f) =>
    '${f.year.toString().padLeft(4, '0')}-${f.month.toString().padLeft(2, '0')}-${f.day.toString().padLeft(2, '0')}';

/// Formatea un monto como pesos: $1,250.50
String pesos(double valor) {
  final negativo = valor < 0;
  final partes = valor.abs().toStringAsFixed(2).split('.');
  final entero = partes[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );
  return '${negativo ? '-' : ''}\$$entero.${partes[1]}';
}
