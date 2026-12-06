/// Categorías de gasto disponibles.
enum Categoria {
  comida('Comida'),
  transporte('Transporte'),
  renta('Renta y servicios'),
  escuela('Escuela'),
  ocio('Ocio'),
  otro('Otro');

  const Categoria(this.nombre);
  final String nombre;
}

const List<String> diasSemana = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

const List<String> municipios = [
  'Dolores Hidalgo C.I.N.',
  'San Miguel de Allende',
  'San Luis de la Paz',
  'San Diego de la Unión',
  'San Felipe',
  'Doctor Mora',
  'Victoria',
  'Xichú',
  'Otro',
];

class Gasto {
  Gasto({
    required this.id,
    required this.concepto,
    required this.monto,
    required this.categoria,
    required this.fecha,
    this.categoriaPersonalizada,
    this.actividadId,
    this.esHormiga = false,
  });

  final int id;
  final String concepto;
  final double monto;
  final Categoria categoria;
  final DateTime fecha;
  final String? categoriaPersonalizada;
  final int? actividadId;
  final bool esHormiga;
  String get nombreCategoria => categoriaPersonalizada ?? categoria.nombre;
}

class Actividad {
  Actividad({
    required this.id,
    required this.nombre,
    required this.dia,
    required this.costo,
    this.categoria = Categoria.otro,
    this.estado = EstadoActividad.pendiente,
    this.montoReal,
    this.esHormiga = false,
    this.categoriaPersonalizada,
  });

  final int id;
  String nombre;

  /// 1 = lunes ... 7 = domingo (igual que DateTime.weekday).
  int dia;
  double costo;
  Categoria categoria;
  EstadoActividad estado;
  double? montoReal;
  bool esHormiga;
  String? categoriaPersonalizada;
  String get nombreCategoria => categoriaPersonalizada ?? categoria.nombre;
  bool get realizada => estado == EstadoActividad.realizada;
}

enum EstadoActividad { pendiente, realizada, omitida }

class GastoFijo {
  GastoFijo(
      {required this.id,
      required this.nombre,
      required this.monto,
      this.activo = true});
  final int id;
  String nombre;
  double monto;
  bool activo;
}

class CategoriaPersonalizada {
  CategoriaPersonalizada(
      {required this.id, required this.nombre, this.activa = true});
  final int id;
  String nombre;
  bool activa;
}

class SemanaGuardada {
  SemanaGuardada(
      {required this.inicio,
      required this.fin,
      required this.presupuesto,
      required this.gastado,
      required this.ahorro,
      required this.actividades});
  final DateTime inicio;
  final DateTime fin;
  final double presupuesto;
  final double gastado;
  final double ahorro;
  final List<Actividad> actividades;
}

class MovimientoAhorro {
  MovimientoAhorro(
      {required this.id,
      required this.monto,
      required this.fecha,
      required this.esRetiro,
      this.nota = ''});
  final int id;
  final double monto;
  final DateTime fecha;
  final bool esRetiro;
  final String nota;
}

class MetaAhorro {
  MetaAhorro({
    required this.nombre,
    required this.objetivo,
    this.ahorrado = 0,
  });

  String nombre;
  double objetivo;
  double ahorrado;

  double get avance =>
      objetivo <= 0 ? 0 : (ahorrado / objetivo).clamp(0.0, 1.0);
}

class ElementoLista {
  ElementoLista({required this.id, required this.texto, this.hecho = false});

  final int id;
  final String texto;
  bool hecho;
}

class Usuario {
  Usuario({
    required this.nombre,
    required this.correo,
    required this.contrasena,
    required this.municipio,
  });

  final String nombre;
  final String correo;
  final String contrasena;
  final String municipio;
}

/// Gasto frecuente guardado como atajo (por ejemplo «Camión $12»).
class Atajo {
  Atajo({
    required this.concepto,
    required this.monto,
    required this.categoria,
    this.categoriaPersonalizada,
  });

  final String concepto;
  final double monto;
  final Categoria categoria;
  final String? categoriaPersonalizada;

  Map<String, dynamic> aMapa() => {
        'concepto': concepto,
        'monto': monto,
        'categoria': categoria.name,
        'categoria_personalizada': categoriaPersonalizada,
      };

  factory Atajo.desdeMapa(Map<String, dynamic> m) => Atajo(
        concepto: m['concepto'] as String? ?? '',
        monto: (m['monto'] as num?)?.toDouble() ?? 0,
        categoria: Categoria.values.firstWhere((c) => c.name == m['categoria'],
            orElse: () => Categoria.otro),
        categoriaPersonalizada: m['categoria_personalizada'] as String?,
      );
}
