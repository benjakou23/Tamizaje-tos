// Lógica pura del clasificador (sin Flutter ni TFLite nativo), para poder
// probarla con `flutter test`.
import 'dart:convert';
import 'dart:typed_data';

import 'preprocesamiento.dart';

/// Forma esperada de la entrada del modelo: [1, 128, 313, 1].
const List<int> formaEntrada = [1, kMels, kFrames, 1];

/// Forma esperada de la salida del modelo: [1, 1].
const List<int> formaSalida = [1, 1];

/// Construye el tensor de entrada [1][banda][tramo][1] a partir de [x]
/// (128*313 valores; índice = banda*313 + tramo).
List<List<List<List<double>>>> construirEntrada(Float32List x) {
  if (x.length != kMels * kFrames) {
    throw ArgumentError('Se esperaban ${kMels * kFrames} valores y hay ${x.length}');
  }
  return List.generate(
    1,
    (_) => List.generate(
      kMels,
      (m) => List.generate(kFrames, (t) => [x[m * kFrames + t]]),
    ),
  );
}

/// Regla de decisión: alerta si la puntuación es mayor o igual al umbral.
bool esAlerta(double puntuacion, double umbral) => puntuacion >= umbral;

bool _igual(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Comprueba las formas y el tipo de los tensores. Lanza [StateError] con la
/// forma real encontrada si no coinciden. [tipo] es el nombre del tipo
/// (p. ej. 'float32').
void validarFormasTensores({
  required List<int> formaEntradaReal,
  required String tipoEntrada,
  required List<int> formaSalidaReal,
  required String tipoSalida,
}) {
  if (!_igual(formaEntradaReal, formaEntrada) || tipoEntrada != 'float32') {
    throw StateError('Entrada del modelo: se esperaba float32 $formaEntrada '
        'y se encontró $tipoEntrada $formaEntradaReal');
  }
  if (!_igual(formaSalidaReal, formaSalida) || tipoSalida != 'float32') {
    throw StateError('Salida del modelo: se esperaba float32 $formaSalida '
        'y se encontró $tipoSalida $formaSalidaReal');
  }
}

/// Contenido de assets/config/clasificador.json.
typedef ConfigClasificador = ({double umbral, String modelo});

ConfigClasificador parsearConfig(String json) {
  final j = jsonDecode(json) as Map<String, dynamic>;
  return (umbral: (j['umbral'] as num).toDouble(), modelo: j['modelo'] as String);
}
