// Determinismo del preprocesamiento: analizar varias veces el mismo audio debe
// dar exactamente el mismo log-Mel (la entrada del modelo). La inferencia con
// TFLite es nativa y no corre en `flutter test`; ver el comentario del último test.
import 'dart:io';
import 'dart:typed_data';

import 'package:epoc_tos/servicios/preprocesamiento.dart';
import 'package:epoc_tos/servicios/wav.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/utilidades_preproceso.dart';

double _diferenciaMaxima(Float32List a, Float32List b) {
  var m = 0.0;
  for (var i = 0; i < a.length; i++) {
    final d = (a[i] - b[i]).abs();
    if (d > m) m = d;
  }
  return m;
}

void main() {
  final fb = cargarBanco();
  final win = cargarHann();
  final audio = aFloat32(leerWavInt16(File('assets/modelo/autoprueba/largo_00.wav').readAsBytesSync()));

  test('10 pasadas del camino completo sobre largo_00 dan el mismo log-Mel (diferencia máxima 0)', () {
    final primera = preprocesar(audio, fb, win);
    var maxima = 0.0;
    for (var i = 1; i < 10; i++) {
      final d = _diferenciaMaxima(primera, preprocesar(audio, fb, win));
      if (d > maxima) maxima = d;
    }
    expect(primera.length, 128 * 313);
    expect(maxima, 0.0, reason: 'diferencia máxima entre pasadas = $maxima');
  });

  test('preprocesar no modifica el audio de entrada', () {
    final copia = Float32List.fromList(audio);
    preprocesar(audio, fb, win);
    expect(_diferenciaMaxima(audio, copia), 0.0);
  });

  test('audios distintos dan log-Mel distintos (la prueba no es trivial)', () {
    final otro = aFloat32(leerWavInt16(File('assets/modelo/autoprueba/largo_01.wav').readAsBytesSync()));
    expect(_diferenciaMaxima(preprocesar(audio, fb, win), preprocesar(otro, fb, win)), greaterThan(0.1));
  });

  test('NOTA: la inferencia TFLite repetida se comprueba en el dispositivo, no aquí', () {
    // `interpreter.run` usa la biblioteca nativa de TFLite, que `flutter test` no carga.
    // En el teléfono, la Autoprueba reproduce las puntuaciones esperadas (±0.01) y el
    // Benchmark ejecuta 130 análisis de largo_00 sin errores, pero no registra cada
    // puntuación, así que la igualdad exacta entre repeticiones del modelo no está medida.
    expect(true, isTrue);
  });
}
