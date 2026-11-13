import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../modelos/resultado_tos.dart';
import 'clasificador.dart';
import 'clasificador_logica.dart';
import 'preprocesamiento.dart';

/// Tiempos de [ClasificadorTflite.medir], en microsegundos.
class TiemposMicros {
  const TiemposMicros({
    required this.preprocesoUs,
    required this.tensorUs,
    required this.inferenciaUs,
    required this.totalUs,
  });

  final int preprocesoUs;
  final int tensorUs;
  final int inferenciaUs;
  final int totalUs;
}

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
      validarFormasTensores(
        formaEntradaReal: ent.shape,
        tipoEntrada: ent.type.name,
        formaSalidaReal: sal.shape,
        tipoSalida: sal.type.name,
      );
    } catch (_) {
      interprete.close();
      rethrow;
    }
    return ClasificadorTflite._(interprete, fb, win, cfg.umbral);
  }

  /// [x]: 128*313 valores, orden [banda][tramo] (índice = banda*313 + tramo).
  double _inferir(Float32List x) {
    final entrada = construirEntrada(x);
    final salida = List.generate(1, (_) => List.filled(1, 0.0));
    _interprete.run(entrada, salida);
    return (salida[0][0] as num).toDouble();
  }

  ResultadoTos _resultado(double puntuacion, int preprocesoMs, int inferenciaMs) =>
      ResultadoTos(
        puntuacion: puntuacion,
        alerta: esAlerta(puntuacion, umbral),
        umbral: umbral,
        preprocesoMs: preprocesoMs,
        inferenciaMs: inferenciaMs,
      );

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
    return _resultado(puntuacion, preprocesoMs, reloj.elapsedMilliseconds);
  }

  /// SOLO DIAGNÓSTICO (autoprueba): salta los pasos 1-3 y parte de una ventana
  /// de 80000 muestras ya cuantizada (int16/32767). No se usa en el flujo normal.
  Future<ResultadoTos> puntuacionDeVentana(Float64List ventanaCuantizada) async {
    final fb = _fb;
    final win = _win;
    final reloj = Stopwatch()..start();
    final logMel = await Isolate.run(() => logMelDeVentana(ventanaCuantizada, fb, win));
    final preprocesoMs = reloj.elapsedMilliseconds;
    reloj.reset();
    final puntuacion = _inferir(logMel);
    return _resultado(puntuacion, preprocesoMs, reloj.elapsedMilliseconds);
  }

  /// SOLO DIAGNÓSTICO (benchmark): mide por separado, en microsegundos, el
  /// preproceso (incluye el arranque del Isolate), la construcción del tensor
  /// de entrada y `interpreter.run`. No altera [clasificar].
  Future<TiemposMicros> medir(Float32List audio16k) async {
    final fb = _fb;
    final win = _win;
    final total = Stopwatch()..start();
    final parcial = Stopwatch()..start();
    final logMel = await Isolate.run(() => preprocesar(audio16k, fb, win));
    final preprocesoUs = parcial.elapsedMicroseconds;
    parcial.reset();
    final entrada = construirEntrada(logMel);
    final tensorUs = parcial.elapsedMicroseconds;
    parcial.reset();
    final salida = List.generate(1, (_) => List.filled(1, 0.0));
    _interprete.run(entrada, salida);
    final inferenciaUs = parcial.elapsedMicroseconds;
    return TiemposMicros(
      preprocesoUs: preprocesoUs,
      tensorUs: tensorUs,
      inferenciaUs: inferenciaUs,
      totalUs: total.elapsedMicroseconds,
    );
  }

  void close() => _interprete.close();
}
