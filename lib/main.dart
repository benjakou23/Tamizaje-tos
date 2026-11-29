import 'package:flutter/material.dart';

import 'pantallas/inicio.dart';
import 'servicios/almacenamiento.dart';
import 'servicios/clasificador.dart';
import 'servicios/clasificador_tflite.dart';
import 'tema/tema_salud.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final almacenamiento = await Almacenamiento.abrir();
  final Clasificador clasificador = await ClasificadorTflite.cargar();
  runApp(EpocTosApp(almacenamiento: almacenamiento, clasificador: clasificador));
}

class EpocTosApp extends StatelessWidget {
  const EpocTosApp({super.key, required this.almacenamiento, required this.clasificador});

  final Almacenamiento almacenamiento;
  final Clasificador clasificador;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tamizaje por tos',
      debugShowCheckedModeBanner: false,
      theme: construirTema(),
      home: Inicio(almacenamiento: almacenamiento, clasificador: clasificador),
    );
  }
}
