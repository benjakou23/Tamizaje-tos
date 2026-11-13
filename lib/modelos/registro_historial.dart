import 'resultado_tos.dart';

/// Una entrada del historial local. No se guarda el audio.
///
/// Los registros del clasificador simulado (versión 1 de la base) no tienen
/// puntuación ni tiempos y su categoría era `alto`/`bajo`: se leen sin error y
/// quedan marcados como antiguos ([esAntiguo]).
class RegistroHistorial {
  const RegistroHistorial({
    this.id,
    required this.fecha,
    required this.categoria,
    required this.duracion,
    this.puntuacion,
    this.preprocesoMs,
    this.inferenciaMs,
  });

  /// Registro nuevo a partir del resultado de un análisis.
  factory RegistroHistorial.deResultado(ResultadoTos r,
          {required DateTime fecha, required Duration duracion}) =>
      RegistroHistorial(
        fecha: fecha,
        categoria: r.categoria,
        duracion: duracion,
        puntuacion: r.puntuacion,
        preprocesoMs: r.preprocesoMs,
        inferenciaMs: r.inferenciaMs,
      );

  final int? id;
  final DateTime fecha;

  /// Null si el valor guardado no es una categoría actual (registro antiguo).
  final CategoriaResultado? categoria;
  final Duration duracion;
  final double? puntuacion;
  final int? preprocesoMs;
  final int? inferenciaMs;

  bool get esAntiguo => categoria == null || puntuacion == null;
  bool get alerta => categoria == CategoriaResultado.posibleAnomalia;

  Map<String, Object?> aMapa() => {
        'fecha_ms': fecha.millisecondsSinceEpoch,
        'categoria': categoria?.name ?? 'antiguo',
        'duracion_ms': duracion.inMilliseconds,
        'puntuacion': puntuacion,
        'preproceso_ms': preprocesoMs,
        'inferencia_ms': inferenciaMs,
      };

  factory RegistroHistorial.deMapa(Map<String, Object?> m) {
    final texto = m['categoria'];
    CategoriaResultado? categoria;
    for (final c in CategoriaResultado.values) {
      if (c.name == texto) categoria = c;
    }
    return RegistroHistorial(
      id: m['id'] as int?,
      fecha: DateTime.fromMillisecondsSinceEpoch(m['fecha_ms'] as int),
      categoria: categoria,
      duracion: Duration(milliseconds: m['duracion_ms'] as int),
      puntuacion: (m['puntuacion'] as num?)?.toDouble(),
      preprocesoMs: (m['preproceso_ms'] as num?)?.toInt(),
      inferenciaMs: (m['inferencia_ms'] as num?)?.toInt(),
    );
  }
}
