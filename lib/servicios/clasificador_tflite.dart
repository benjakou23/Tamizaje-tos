import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../modelos/resultado_tos.dart';
import 'clasificador.dart';
import 'preprocesamiento.dart';

/// Clasificador real: CNN propia (TFLite) sobre log-Mel.
/// Entrada float32 [1,128,313,1]; salida float32 [1,1] (sigmoide).
class ClasificadorTflite implements Clasificador {
  ClasificadorTflite._(this._interprete, this._fb, this._win, this.umbral);

  final Interpreter _interprete;
  final Float32List _fb;
  final Float32List _win;
  final double umbral;

  static Future<Float32List> _cargarF32(String asset, int cantidad) async {
    final datos = await rootBundle.load(asset);
    // Copia a un Uint8List nuevo para garantizar la alineación.
    final bytes = Uint8List.fromList(
        datos.buffer.asUint8List(datos.offsetInBytes, datos.lengthInBytes));
    if (bytes.length != cantidad * 4) {
      throw StateError('$asset: se esperaban $cantidad valores float32 '
          '(${cantidad * 4} bytes) y hay ${bytes.length} bytes');
    }
    return bytes.buffer.asFloat32List();
  }

  static Future<ClasificadorTflite> cargar() async {
    final cfg = await cargarConfig();
    final fb = await _cargarF32('assets/modelo/mel_filterbank_128x513_f32le.bin', kMels * kBins);
    final win = await _cargarF32('assets/modelo/hann_1024_f32le.bin', kNFft);
    final interprete = await Interpreter.fromAsset(
      'assets/modelo/${cfg.modelo}',
      options: InterpreterOptions()..threads = 2,
    );
    try {
      final ent = interprete.getInputTensor(0);
      final sal = interprete.getOutputTensor(0);
      if (!_igual(ent.shape, const [1, kMels, kFrames, 1]) || ent.type != TensorType.float32) {
        throw StateError('Entrada del modelo: se esperaba float32 '
            '[1, $kMels, $kFrames, 1] y se encontró ${ent.type} ${ent.shape}');
      }
      if (!_igual(sal.shape, const [1, 1]) || sal.type != TensorType.float32) {
        throw StateError('Salida del modelo: se esperaba float32 [1, 1] '
            'y se encontró ${sal.type} ${sal.shape}');
      }
    } catch (_) {
      interprete.close();
      rethrow;
    }
    return ClasificadorTflite._(interprete, fb, win, cfg.umbral);
  }

  static bool _igual(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// [x]: 128*313 valores, orden [banda][tramo] (índice = banda*313 + tramo).
  double _inferir(Float32List x) {
    final entrada = List.generate(
      1,
      (_) => List.generate(
        kMels,
        (m) => List.generate(kFrames, (t) => [x[m * kFrames + t]]),
      ),
    );
    final salida = List.generate(1, (_) => List.filled(1, 0.0));
    _interprete.run(entrada, salida);
    return (salida[0][0] as num).toDouble();
  }

  @override
  Future<ResultadoTos> clasificar(Float32List audio16k) async {
    // Copias locales para que la clausura del Isolate no capture `this`.
    final fb = _fb;
    final win = _win;
    final reloj = Stopwatch()..start();
    final logMel = await Isolate.run(() => preprocesar(audio16k, fb, win));
    final preprocesoMs = reloj.elapsedMilliseconds;
    reloj.reset();
    final puntuacion = _inferir(logMel);
    final inferenciaMs = reloj.elapsedMilliseconds;
    return ResultadoTos(
      puntuacion: puntuacion,
      alerta: puntuacion >= umbral,
      umbral: umbral,
      preprocesoMs: preprocesoMs,
      inferenciaMs: inferenciaMs,
    );
  }

  void close() => _interprete.close();
}
