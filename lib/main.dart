import 'package:flutter/material.dart';

import 'pantallas/inicio.dart';
import 'servicios/almacenamiento.dart';
import 'servicios/clasificador.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final almacenamiento = await Almacenamiento.abrir();
  final umbral = await cargarUmbral();
  // TODO: reemplazar por el clasificador real (ONNX Runtime) cuando esté listo.
  final Clasificador clasificador = ClasificadorSimulado(umbral: umbral);
  runApp(EpocTosApp(almacenamiento: almacenamiento, clasificador: clasificador));
}

class EpocTosApp extends StatelessWidget {
  const EpocTosApp({super.key, required this.almacenamiento, required this.clasificador});

  final Almacenamiento almacenamiento;
  final Clasificador clasificador;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tamizaje de tos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F6E8C)),
      ),
      home: Inicio(almacenamiento: almacenamiento, clasificador: clasificador),
    );
  }
}
