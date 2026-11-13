// Pruebas de la lógica pura del clasificador. No carga TFLite nativo.
import 'dart:io';
import 'dart:typed_data';

import 'package:epoc_tos/servicios/clasificador_logica.dart';
import 'package:epoc_tos/servicios/preprocesamiento.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('(a) tensor de entrada', () {
    final x = Float32List.fromList(List.generate(kMels * kFrames, (i) => i.toDouble()));
    final t = construirEntrada(x);

    test('forma [1,128,313,1]', () {
      expect(t.length, 1);
      expect(t[0].length, kMels);
      expect(t[0][0].length, kFrames);
      expect(t[0][0][0].length, 1);
    });

    test('índice = banda*313 + tramo en posiciones concretas', () {
      expect(t[0][0][0][0], 0.0);
      expect(t[0][0][1][0], 1.0); // mismo banda, siguiente tramo
      expect(t[0][1][0][0], 313.0); // siguiente banda, tramo 0
      expect(t[0][5][7][0], 5 * 313 + 7.0);
      expect(t[0][127][312][0], 128 * 313 - 1.0);
    });

    test('rechaza un tamaño distinto', () {
      expect(() => construirEntrada(Float32List(10)), throwsArgumentError);
    });
  });

  group('(b) regla de decisión', () {
    test('alerta = puntuacion >= umbral', () {
      expect(esAlerta(0.7, 0.6199), isTrue);
      expect(esAlerta(0.5, 0.6199), isFalse);
    });

    test('puntuacion == umbral es alerta', () {
      expect(esAlerta(0.6199, 0.6199), isTrue);
    });

    test('justo por debajo del umbral no es alerta', () {
      expect(esAlerta(0.6198999, 0.6199), isFalse);
    });
  });

  group('(c) assets/config/clasificador.json', () {
    test('umbral 0.6199 y nombre del modelo', () {
      final cfg = parsearConfig(File('assets/config/clasificador.json').readAsStringSync());
      expect(cfg.umbral, 0.6199);
      expect(cfg.modelo, 'cnn_propia_rango_dinamico.tflite');
    });

    test('el modelo indicado existe en assets/modelo/', () {
      final cfg = parsearConfig(File('assets/config/clasificador.json').readAsStringSync());
      expect(File('assets/modelo/${cfg.modelo}').existsSync(), isTrue);
    });
  });

  group('(d) validación de formas de tensor', () {
    test('formas correctas: no lanza', () {
      expect(
        () => validarFormasTensores(
          formaEntradaReal: [1, 128, 313, 1],
          tipoEntrada: 'float32',
          formaSalidaReal: [1, 1],
          tipoSalida: 'float32',
        ),
        returnsNormally,
      );
    });

    test('entrada con otra forma: lanza y muestra la forma real', () {
      expect(
        () => validarFormasTensores(
          formaEntradaReal: [1, 313, 128, 1],
          tipoEntrada: 'float32',
          formaSalidaReal: [1, 1],
          tipoSalida: 'float32',
        ),
        throwsA(isA<StateError>().having((e) => e.message, 'mensaje', contains('[1, 313, 128, 1]'))),
      );
    });

    test('salida con otra forma: lanza', () {
      expect(
        () => validarFormasTensores(
          formaEntradaReal: [1, 128, 313, 1],
          tipoEntrada: 'float32',
          formaSalidaReal: [1, 2],
          tipoSalida: 'float32',
        ),
        throwsStateError,
      );
    });

    test('tipo distinto de float32: lanza', () {
      expect(
        () => validarFormasTensores(
          formaEntradaReal: [1, 128, 313, 1],
          tipoEntrada: 'int8',
          formaSalidaReal: [1, 1],
          tipoSalida: 'float32',
        ),
        throwsStateError,
      );
    });
  });
}
