// Estadística descriptiva en Dart puro (sin Flutter).

List<double> _ordenada(List<double> v) {
  if (v.isEmpty) throw ArgumentError('La lista está vacía');
  return List<double>.of(v)..sort();
}

/// Percentil [p] (0 a 100) con interpolación lineal entre rangos (igual que
/// numpy.percentile por defecto). No modifica [datos].
double percentil(List<double> datos, double p) {
  if (p < 0 || p > 100) throw ArgumentError('p debe estar entre 0 y 100');
  final s = _ordenada(datos);
  final pos = (s.length - 1) * p / 100.0;
  final i = pos.floor();
  final f = pos - i;
  if (i + 1 >= s.length) return s[i];
  return s[i] + (s[i + 1] - s[i]) * f;
}

double mediana(List<double> datos) => percentil(datos, 50);

double percentil95(List<double> datos) => percentil(datos, 95);

class Resumen {
  const Resumen({
    required this.minimo,
    required this.mediana,
    required this.p95,
    required this.maximo,
  });

  final double minimo;
  final double mediana;
  final double p95;
  final double maximo;
}

Resumen resumir(List<double> datos) {
  final s = _ordenada(datos);
  return Resumen(
    minimo: s.first,
    mediana: mediana(s),
    p95: percentil95(s),
    maximo: s.last,
  );
}

/// Cambio porcentual de [final_] respecto a [inicial]: 100*(final-inicial)/inicial.
double cambioPorcentual(double inicial, double final_) {
  if (inicial == 0) throw ArgumentError('El valor inicial es 0');
  return 100.0 * (final_ - inicial) / inicial;
}
