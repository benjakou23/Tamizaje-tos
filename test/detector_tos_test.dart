import 'dart:typed_data';

import 'package:epoc_tos/servicios/detector_tos.dart';
import 'package:flutter_test/flutter_test.dart';

class _DetectorFalso implements DetectorTos {
  _DetectorFalso(this.respuesta);
  final bool respuesta;
  int llamadas = 0;

  @override
  Future<bool> contieneTos(Float32List audio16k) async {
    llamadas++;
    return respuesta;
  }
}

Float32List _rampa(int n) => Float32List.fromList(List.generate(n, (i) => (i + 1) / n));

void main() {
  group('ventanasYamnet', () {
    test('5 s: 9 ventanas de 15600; la 2.ª empieza en la muestra 8000', () {
      final audio = _rampa(80000);
      final v = ventanasYamnet(audio);
      // (80000 - 15600) ~/ 8000 + 1 = 9
      expect(v.length, 9);
      expect(v.every((w) => w.length == muestrasVentanaYamnet), isTrue);
      expect(v[0][0], audio[0]);
      expect(v[1][0], audio[8000]);
      expect(v[1][15599], audio[8000 + 15599]);
    });

    test('audio de 0.5 s: una ventana rellena con ceros', () {
      final audio = _rampa(8000);
      final v = ventanasYamnet(audio);
      expect(v.length, 1);
      expect(v[0].length, muestrasVentanaYamnet);
      expect(v[0][7999], audio[7999]);
      expect(v[0].sublist(8000).every((x) => x == 0), isTrue);
    });

    test('audio de exactamente una ventana: una ventana', () {
      expect(ventanasYamnet(_rampa(muestrasVentanaYamnet)).length, 1);
    });
  });

  group('hayTos', () {
    test('bajo, igual y sobre el umbral', () {
      expect(hayTos([0.1, 0.29]), isFalse);
      expect(hayTos([0.1, umbralTos]), isTrue);
      expect(hayTos([0.0, 0.9]), isTrue);
    });
    test('lista vacía: false', () => expect(hayTos(const []), isFalse));
    test('umbral personalizado', () => expect(hayTos([0.5], umbral: 0.6), isFalse));
  });

  test('DetectorTosPermisivo siempre acepta', () async {
    expect(await const DetectorTosPermisivo().contieneTos(Float32List(10)), isTrue);
  });

  group('claveRechazo', () {
    final tos = Float32List.fromList(List.generate(48000, (i) => i.isEven ? 0.2 : -0.2));
    const minimo = 48000;

    test('corta: no consulta al detector', () async {
      final d = _DetectorFalso(true);
      expect(await claveRechazo(Float32List(100), d, minMuestras: minimo), 'grab.corta');
      expect(d.llamadas, 0);
    });
    test('casi silencio: no consulta al detector', () async {
      final d = _DetectorFalso(true);
      expect(await claveRechazo(Float32List(48000), d, minMuestras: minimo), 'grab.silencio');
      expect(d.llamadas, 0);
    });
    test('sin tos', () async {
      final d = _DetectorFalso(false);
      expect(await claveRechazo(tos, d, minMuestras: minimo), 'grab.sintos');
      expect(d.llamadas, 1);
    });
    test('con tos: sin rechazo', () async {
      expect(await claveRechazo(tos, _DetectorFalso(true), minMuestras: minimo), isNull);
    });
  });
}
