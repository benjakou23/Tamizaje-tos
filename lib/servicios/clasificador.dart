import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

import '../modelos/resultado_tos.dart';

/// Interfaz del clasificador. La app solo depende de esta clase.
abstract class Clasificador {
  /// [audio16k]: audio mono a 16 kHz, valores en [-1, 1].
  Future<ResultadoTos> clasificar(Float32List audio16k);
}

/// Umbral de decisión, leído de assets/config/clasificador.json para poder
/// reemplazarlo sin tocar el código.
Future<double> cargarUmbral() async {
  final texto = await rootBundle.loadString('assets/config/clasificador.json');
  return (jsonDecode(texto)['umbral'] as num).toDouble();
}

/// Clasificador de prueba: probabilidad pseudoaleatoria estable según el
/// contenido del audio (el mismo audio da siempre el mismo resultado).
///
/// TODO: aquí irá el clasificador real (ONNX Runtime): CNN + OPERA-CE con el
/// log-Mel del modelo, primeros 8 s del audio, y el umbral del modelo final.
class ClasificadorSimulado implements Clasificador {
  ClasificadorSimulado({required this.umbral});

  final double umbral;

  @override
  Future<ResultadoTos> clasificar(Float32List audio16k) async {
    // FNV-1a sobre las muestras cuantizadas.
    var h = 0x811c9dc5;
    for (final x in audio16k) {
      h ^= (x * 32767).round() & 0xffff;
      h = (h * 0x01000193) & 0xffffffff;
    }
    final p = (h % 10000) / 10000.0;
    return ResultadoTos(
      probabilidad: p,
      categoria: p >= umbral ? CategoriaRiesgo.alto : CategoriaRiesgo.bajo,
    );
  }
}
