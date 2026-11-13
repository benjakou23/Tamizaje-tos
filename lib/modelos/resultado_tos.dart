/// Mensaje fijo que acompaña a todo resultado.
const String mensajeOrientativo = 'Resultado orientativo. No reemplaza una evaluación médica.';

/// Las dos categorías que muestra la app. No son un diagnóstico.
enum CategoriaResultado {
  posibleAnomalia('Posible anomalía respiratoria'),
  sinPatronDeAlerta('Sin patrón de alerta');

  const CategoriaResultado(this.etiqueta);
  final String etiqueta;
}

class ResultadoTos {
  const ResultadoTos({
    required this.puntuacion,
    required this.alerta,
    required this.umbral,
    required this.preprocesoMs,
    required this.inferenciaMs,
  });

  /// Salida del modelo (0 a 1). NO es una probabilidad de enfermedad ni una
  /// medida de certeza clínica.
  final double puntuacion;

  /// `puntuacion >= umbral`.
  final bool alerta;
  final double umbral;
  final int preprocesoMs;
  final int inferenciaMs;

  CategoriaResultado get categoria =>
      alerta ? CategoriaResultado.posibleAnomalia : CategoriaResultado.sinPatronDeAlerta;
}
