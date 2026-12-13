import 'dart:typed_data';

import 'package:tflite_flutter/tflite_flutter.dart';

import 'detector_tos.dart';

/// Detector real: YAMNet (Google, Apache 2.0, AudioSet) en TFLite.
/// Entrada float32 [15600]; salida float32 [1,521] con puntuaciones por clase.
class DetectorTosYamnet implements DetectorTos {
  DetectorTosYamnet._(this._interprete);

  final Interpreter _interprete;

  static Future<DetectorTosYamnet> cargar() async {
    final interprete = await Interpreter.fromAsset('assets/modelo/yamnet.tflite');
    try {
      final forma = interprete.getInputTensor(0).shape;
      if (forma.length != 1 || forma[0] != muestrasVentanaYamnet) {
        throw StateError('YAMNet: se esperaba entrada [$muestrasVentanaYamnet] y hay $forma');
      }
      final salida = interprete.getOutputTensor(0).shape;
      if (salida.length != 2 || salida[0] != 1 || salida[1] != 521) {
        throw StateError('YAMNet: se esperaba salida [1, 521] y hay $salida');
      }
    } catch (_) {
      interprete.close();
      rethrow;
    }
    return DetectorTosYamnet._(interprete);
  }

  @override
  Future<bool> contieneTos(Float32List audio16k) async {
    for (final ventana in ventanasYamnet(audio16k)) {
      final salida = [List<double>.filled(521, 0.0)];
      _interprete.run(ventana, salida);
      if (hayTos([salida[0][indiceTosYamnet]])) return true;
    }
    return false;
  }

  /// Máximo de la clase Cough en TODAS las ventanas (no corta antes). Para diagnóstico.
  Future<double> puntuacionMaxima(Float32List audio16k) async {
    var maxima = 0.0;
    for (final ventana in ventanasYamnet(audio16k)) {
      final salida = [List<double>.filled(521, 0.0)];
      _interprete.run(ventana, salida);
      final p = salida[0][indiceTosYamnet];
      if (p > maxima) maxima = p;
    }
    return maxima;
  }

  void close() => _interprete.close();
}
