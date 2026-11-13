import '../modelos/registro_historial.dart';

const cabeceraCsv = 'fecha_iso,puntuacion,alerta,duracion_s,preproceso_ms,inferencia_ms';

/// CSV de los registros nuevos (con puntuación). Los antiguos se excluyen.
/// La fecha va en UTC (ISO 8601) para que no dependa de la zona horaria.
String generarCsv(List<RegistroHistorial> registros) {
  final filas = <String>[cabeceraCsv];
  for (final r in registros) {
    if (r.esAntiguo) continue;
    filas.add([
      r.fecha.toUtc().toIso8601String(),
      r.puntuacion.toString(),
      r.alerta ? '1' : '0',
      (r.duracion.inMilliseconds / 1000).toStringAsFixed(2),
      r.preprocesoMs?.toString() ?? '',
      r.inferenciaMs?.toString() ?? '',
    ].join(','));
  }
  return '${filas.join('\n')}\n';
}
