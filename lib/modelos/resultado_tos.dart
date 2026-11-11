/// Categoría de riesgo que muestra la app. Nunca se usa "sano" ni "sin EPOC".
enum CategoriaRiesgo { alto, bajo }

class ResultadoTos {
  const ResultadoTos({required this.probabilidad, required this.categoria});

  /// Probabilidad estimada por el clasificador (0 a 1).
  final double probabilidad;
  final CategoriaRiesgo categoria;
}
