import 'resultado_tos.dart';

/// Una entrada del historial local. No se guarda el audio.
class RegistroHistorial {
  const RegistroHistorial({
    this.id,
    required this.fecha,
    required this.categoria,
    required this.duracion,
  });

  final int? id;
  final DateTime fecha;
  final CategoriaResultado categoria;
  final Duration duracion;

  Map<String, Object?> aMapa() => {
        'fecha_ms': fecha.millisecondsSinceEpoch,
        'categoria': categoria.name,
        'duracion_ms': duracion.inMilliseconds,
      };

  factory RegistroHistorial.deMapa(Map<String, Object?> m) => RegistroHistorial(
        id: m['id'] as int?,
        fecha: DateTime.fromMillisecondsSinceEpoch(m['fecha_ms'] as int),
        categoria: CategoriaResultado.values.byName(m['categoria'] as String),
        duracion: Duration(milliseconds: m['duracion_ms'] as int),
      );
}
