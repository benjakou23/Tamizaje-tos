// Arranque de DEMOSTRACIÓN para capturar la pantalla de resultado sin micrófono.
// Clasifica con el modelo REAL el audio assets/modelo/autoprueba/largo_00.wav y lo
// muestra junto con respuestas de cuestionario de ejemplo. NO es la app: solo cambia
// la fuente del audio (un asset en lugar del micrófono).
//
//   flutter build apk --release -t tool/demo_resultado.dart
import 'dart:typed_data';

import 'package:epoc_tos/idioma/ambito.dart';
import 'package:epoc_tos/idioma/idioma.dart';
import 'package:epoc_tos/modelos/cuestionario.dart';
import 'package:epoc_tos/pantallas/resultado.dart';
import 'package:epoc_tos/servicios/ayuda.dart';
import 'package:epoc_tos/servicios/clasificador_tflite.dart';
import 'package:epoc_tos/servicios/voz.dart';
import 'package:epoc_tos/servicios/wav.dart';
import 'package:epoc_tos/tema/tema_salud.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final clasificador = await ClasificadorTflite.cargar();
  final datos = await rootBundle.load('assets/modelo/autoprueba/largo_00.wav');
  final pcm = leerWavInt16(
      Uint8List.sublistView(datos.buffer.asUint8List(datos.offsetInBytes, datos.lengthInBytes)));
  final resultado = await clasificador.clasificar(aFloat32(pcm));
  runApp(Ambito(
    controlador: ControladorIdioma(Idioma.es),
    voz: VozTts(),
    lanzador: LanzadorUrl(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: construirTema(),
      home: PantallaResultado(
        resultado: resultado,
        respuestas: const RespuestasCuestionario(
          edad: RangoEdad.de50a59,
          tabaquismo: Tabaquismo.exFumador,
          humoLena: HumoLena.aDiario,
          duracionTos: DuracionTos.menosDe3Semanas,
          sintomas: {Sintoma.faltaAire, Sintoma.flema},
        ),
      ),
    ),
  ));
}
