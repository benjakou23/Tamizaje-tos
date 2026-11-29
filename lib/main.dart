import 'package:flutter/material.dart';

import 'pantallas/inicio.dart';
import 'pantallas/onboarding.dart';
import 'servicios/almacenamiento.dart';
import 'servicios/clasificador.dart';
import 'servicios/clasificador_tflite.dart';
import 'tema/tema_salud.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final almacenamiento = await Almacenamiento.abrir();
  final Clasificador clasificador = await ClasificadorTflite.cargar();
  final vistoOnboarding =
      await almacenamiento.leerAjuste(Almacenamiento.claveOnboarding) == '1';
  runApp(EpocTosApp(
    almacenamiento: almacenamiento,
    clasificador: clasificador,
    mostrarOnboarding: !vistoOnboarding,
  ));
}

class EpocTosApp extends StatelessWidget {
  const EpocTosApp({
    super.key,
    required this.almacenamiento,
    required this.clasificador,
    this.mostrarOnboarding = false,
  });

  final Almacenamiento almacenamiento;
  final Clasificador clasificador;

  /// true la primera vez: se muestra la bienvenida antes del inicio.
  final bool mostrarOnboarding;

  @override
  Widget build(BuildContext context) {
    final inicio = Inicio(almacenamiento: almacenamiento, clasificador: clasificador);
    return MaterialApp(
      title: 'Tamizaje por tos',
      debugShowCheckedModeBanner: false,
      theme: construirTema(),
      home: mostrarOnboarding
          ? Builder(
              builder: (context) => Onboarding(alTerminar: () async {
                final nav = Navigator.of(context);
                await almacenamiento.guardarAjuste(Almacenamiento.claveOnboarding, '1');
                nav.pushReplacement(MaterialPageRoute(builder: (_) => inicio));
              }),
            )
          : inicio,
    );
  }
}
