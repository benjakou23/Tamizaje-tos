import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:epoc_tos/servicios/validacion_audio.dart';
import 'package:epoc_tos/servicios/wav.dart';
import 'package:flutter_test/flutter_test.dart';

Float32List _tono(double amplitud, {int n = 16000 * 4, double hz = 200}) =>
    Float32List.fromList(
        List.generate(n, (i) => amplitud * math.sin(2 * math.pi * hz * i / 16000)));

Float32List _wav(String ruta) => aFloat32(leerWavInt16(File(ruta).readAsBytesSync()));

void main() {
  test('el umbral es 0.005 y el mensaje es el acordado', () {
    expect(rmsMinimo, 0.005);
    expect(mensajeCasiSilencio,
        'Grabación casi silenciosa. Repite la grabación en un lugar más tranquilo y acerca el teléfono.');
  });

  group('rms', () {
    test('audio vacío', () => expect(rms(Float32List(0)), 0));
    test('silencio total', () => expect(rms(Float32List(48000)), 0));
    test('tono de amplitud A tiene RMS A/√2', () {
      expect(rms(_tono(0.5)), closeTo(0.5 / math.sqrt2, 1e-4));
      expect(rms(_tono(1.0)), closeTo(1 / math.sqrt2, 1e-4));
    });
    test('señal constante: RMS = |valor|', () {
      expect(rms(Float32List.fromList(List.filled(100, -0.25))), closeTo(0.25, 1e-7));
    });
  });

  group('esCasiSilencio', () {
    test('silencio total se rechaza', () => expect(esCasiSilencio(Float32List(48000)), isTrue));

    test('audio vacío se rechaza', () => expect(esCasiSilencio(Float32List(0)), isTrue));

    test('ruido muy bajo (RMS ≈ 0.001) se rechaza', () {
      final r = math.Random(1);
      // Uniforme en ±0.00173 -> RMS ≈ 0.001.
      final ruido = Float32List.fromList(
          List.generate(48000, (_) => (r.nextDouble() * 2 - 1) * 0.00173));
      expect(rms(ruido), closeTo(0.001, 2e-4));
      expect(esCasiSilencio(ruido), isTrue);
    });

    test('tono con RMS justo por debajo del umbral se rechaza', () {
      // RMS = A/√2 -> A = 0.0049*√2 ≈ 0.00693 -> RMS 0.0049
      expect(esCasiSilencio(_tono(0.0049 * math.sqrt2)), isTrue);
    });

    test('tono con RMS justo por encima del umbral no se rechaza', () {
      expect(esCasiSilencio(_tono(0.0051 * math.sqrt2)), isFalse);
    });

    test('el umbral es configurable', () {
      final t = _tono(0.1);
      expect(esCasiSilencio(t, minimo: 0.5), isTrue);
      expect(esCasiSilencio(t, minimo: 0.01), isFalse);
    });
  });

  group('audios reales incluidos NO se rechazan', () {
    for (final ruta in [
      'assets/modelo/autoprueba/largo_00.wav',
      'assets/modelo/autoprueba/largo_01.wav',
      'assets/modelo/autoprueba/largo_02.wav',
      for (var i = 0; i < 6; i++) 'assets/modelo/golden/golden_0$i.wav',
    ]) {
      test(ruta.split('/').last, () {
        final a = _wav(ruta);
        expect(esCasiSilencio(a), isFalse, reason: 'rms=${rms(a)}');
      });
    }

    test('largo_00 tiene un margen amplio sobre el umbral (>3x)', () {
      expect(rms(_wav('assets/modelo/autoprueba/largo_00.wav')), greaterThan(3 * rmsMinimo));
    });
  });
}
