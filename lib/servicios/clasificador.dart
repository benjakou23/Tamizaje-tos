import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;

import '../modelos/resultado_tos.dart';

/// Interfaz del clasificador. La app solo depende de esta clase.
abstract class Clasificador {
  /// [audio16k]: audio mono a 16 kHz, valores en [-1, 1].
  Future<ResultadoTos> clasificar(Float32List audio16k);
}

/// Configuración leída de assets/config/clasificador.json.
Future<({double umbral, String modelo})> cargarConfig() async {
  final texto = await rootBundle.loadString('assets/config/clasificador.json');
  final j = jsonDecode(texto) as Map<String, dynamic>;
  return (umbral: (j['umbral'] as num).toDouble(), modelo: j['modelo'] as String);
}

/// Umbral de decisión, leído de assets/config/clasificador.json.
Future<double> cargarUmbral() async => (await cargarConfig()).umbral;

/// Clasificador de prueba: puntuación pseudoaleatoria estable según el
/// contenido del audio (el mismo audio da siempre el mismo resultado).
/// Solo se conserva porque lo usa test/clasificador_test.dart (se reescribe en
/// la Etapa 5).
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
      puntuacion: p,
      alerta: p >= umbral,
      umbral: umbral,
      preprocesoMs: 0,
      inferenciaMs: 0,
    );
  }
}
