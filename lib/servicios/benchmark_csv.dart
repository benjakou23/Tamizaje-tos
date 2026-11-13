// CSV del benchmark (Dart puro).
import 'estadisticas.dart';

const cabeceraBenchmark = 'dispositivo,android,ram_gb,observaciones,fecha_iso,metrica,'
    'min_ms,mediana_ms,p95_ms,max_ms,estab_primeras10_ms,estab_ultimas10_ms,'
    'estab_cambio_pct,rss_antes_mb,rss_despues_mb';

/// Escapa un campo CSV: entre comillas si contiene coma, comilla o salto de línea.
String campoCsv(String v) {
  if (v.contains(',') || v.contains('"') || v.contains('\n') || v.contains('\r')) {
    return '"${v.replaceAll('"', '""')}"';
  }
  return v;
}

class DatosBenchmark {
  const DatosBenchmark({
    required this.dispositivo,
    required this.android,
    required this.ramGb,
    required this.observaciones,
    required this.fecha,
    required this.metricas,
    required this.primeras10Ms,
    required this.ultimas10Ms,
    required this.cambioPct,
    required this.rssAntesMb,
    required this.rssDespuesMb,
  });

  final String dispositivo;
  final String android;
  final String ramGb;
  final String observaciones;
  final DateTime fecha;

  /// Nombre de la métrica -> resumen en milisegundos.
  final Map<String, Resumen> metricas;
  final double primeras10Ms;
  final double ultimas10Ms;
  final double cambioPct;
  final double rssAntesMb;
  final double rssDespuesMb;
}

String generarCsvBenchmark(DatosBenchmark d) {
  String n(double v) => v.toStringAsFixed(3);
  final filas = <String>[cabeceraBenchmark];
  d.metricas.forEach((nombre, r) {
    filas.add([
      campoCsv(d.dispositivo),
      campoCsv(d.android),
      campoCsv(d.ramGb),
      campoCsv(d.observaciones),
      d.fecha.toUtc().toIso8601String(),
      nombre,
      n(r.minimo),
      n(r.mediana),
      n(r.p95),
      n(r.maximo),
      n(d.primeras10Ms),
      n(d.ultimas10Ms),
      d.cambioPct.toStringAsFixed(2),
      d.rssAntesMb.toStringAsFixed(1),
      d.rssDespuesMb.toStringAsFixed(1),
    ].join(','));
  });
  return '${filas.join('\n')}\n';
}
