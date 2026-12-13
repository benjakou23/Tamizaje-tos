// Arranque de DEMOSTRACIÓN para capturar el filtro de tos sin micrófono.
// Pasa por el detector REAL (YAMNet) tres audios de tos real (assets) y cuatro sonidos
// sintetizados, y muestra la puntuación máxima de Cough y si se analizarían o se
// rechazarían. NO es la app: solo cambia la fuente del audio.
//
//   flutter build apk --release -t tool/demo_detector_tos.dart
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:epoc_tos/idioma/ambito.dart';
import 'package:epoc_tos/idioma/idioma.dart';
import 'package:epoc_tos/servicios/ayuda.dart';
import 'package:epoc_tos/servicios/detector_tos.dart';
import 'package:epoc_tos/servicios/detector_tos_tflite.dart';
import 'package:epoc_tos/servicios/voz.dart';
import 'package:epoc_tos/servicios/wav.dart';
import 'package:epoc_tos/tema/componentes.dart';
import 'package:epoc_tos/tema/tema_salud.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

const int _fs = 16000;
const int _n = 5 * _fs;

Float32List _generar(double Function(int i) f) =>
    Float32List.fromList(List.generate(_n, f));

double _seno(double hz, int i) => math.sin(2 * math.pi * hz * i / _fs);

Float32List _tono() => _generar((i) => 0.2 * _seno(440, i));

Float32List _ruido() {
  final r = math.Random(0);
  double normal() {
    final u1 = 1 - r.nextDouble();
    final u2 = r.nextDouble();
    return math.sqrt(-2 * math.log(u1)) * math.cos(2 * math.pi * u2);
  }

  return _generar((i) => 0.05 * normal());
}

Float32List _acorde() => _generar(
    (i) => 0.1 * (_seno(261.63, i) + _seno(329.63, i) + _seno(392.0, i)));

Float32List _melodia() {
  const notas = [261.63, 329.63, 392.0, 523.25, 392.0, 329.63];
  final r = math.Random(1);
  final x = List<double>.filled(_n, 0);
  for (var i = 0; i < _n; i++) {
    final nota = notas[(i ~/ (_fs ~/ 4)) % notas.length];
    final t = (i % (_fs ~/ 4)) / (_fs / 4);
    x[i] = 0.2 * _seno(nota, i) * (1 - 0.5 * t);
    final tp = (i % (_fs ~/ 2)) / _fs; // segundos desde el último golpe
    if (tp < 0.05) x[i] += 0.1 * (r.nextDouble() * 2 - 1) * math.exp(-tp * 60);
  }
  final pico = x.map((v) => v.abs()).reduce(math.max);
  return Float32List.fromList(x.map((v) => v * 0.3 / pico).toList());
}

class _Fila {
  _Fila(this.nombre, this.puntuacion);
  final String nombre;
  final double puntuacion;
  bool get seAnaliza => hayTos([puntuacion]);
}

Future<Float32List> _asset(String ruta) async {
  final datos = await rootBundle.load(ruta);
  final pcm = leerWavInt16(
      Uint8List.sublistView(datos.buffer.asUint8List(datos.offsetInBytes, datos.lengthInBytes)));
  return aFloat32(pcm);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final detector = await DetectorTosYamnet.cargar();
  final audios = <String, Float32List>{
    for (var k = 0; k < 3; k++)
      'Tos real ${k + 1} (largo_0$k)': await _asset('assets/modelo/autoprueba/largo_0$k.wav'),
    'Tono 440 Hz': _tono(),
    'Ruido blanco': _ruido(),
    'Acorde (do-mi-sol)': _acorde(),
    'Melodía con percusión': _melodia(),
  };
  final filas = <_Fila>[
    for (final e in audios.entries) _Fila(e.key, await detector.puntuacionMaxima(e.value)),
  ];
  runApp(Ambito(
    controlador: ControladorIdioma(Idioma.es),
    voz: VozTts(),
    lanzador: LanzadorUrl(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: construirTema(),
      home: _Pantalla(filas),
    ),
  ));
}

class _Pantalla extends StatelessWidget {
  const _Pantalla(this.filas);
  final List<_Fila> filas;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prueba del filtro de tos')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(MedidasSalud.margen),
          children: [
            for (final f in filas)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(f.nombre),
                subtitle: Text('Tos máx: ${f.puntuacion.toStringAsFixed(3)}'),
                trailing: f.seAnaliza
                    ? const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 6),
                        Text('Se analiza'),
                      ])
                    : const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.block, color: Colors.red),
                        SizedBox(width: 6),
                        Text('Se rechaza'),
                      ]),
              ),
            const SizedBox(height: 16),
            Text('Aviso que ve la persona si no hay tos:',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            const AvisoGrabacion('grab.sintos'),
          ],
        ),
      ),
    );
  }
}
