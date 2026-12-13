import 'package:flutter/material.dart';

import 'idioma/ambito.dart';
import 'idioma/idioma.dart';
import 'pantallas/inicio.dart';
import 'pantallas/onboarding.dart';
import 'servicios/almacenamiento.dart';
import 'servicios/ayuda.dart';
import 'servicios/clasificador.dart';
import 'servicios/clasificador_tflite.dart';
import 'servicios/detector_tos.dart';
import 'servicios/detector_tos_tflite.dart';
import 'servicios/voz.dart';
import 'tema/tema_salud.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final almacenamiento = await Almacenamiento.abrir();
  final Clasificador clasificador = await ClasificadorTflite.cargar();
  final DetectorTos detector = await DetectorTosYamnet.cargar();
  final vistoOnboarding =
      await almacenamiento.leerAjuste(Almacenamiento.claveOnboarding) == '1';
  final idioma = Idioma.deCodigo(await almacenamiento.leerAjuste(Almacenamiento.claveIdioma));
  runApp(EpocTosApp(
    almacenamiento: almacenamiento,
    clasificador: clasificador,
    detector: detector,
    mostrarOnboarding: !vistoOnboarding,
    idiomaInicial: idioma,
    voz: VozTts(),
    lanzador: LanzadorUrl(),
  ));
}

class EpocTosApp extends StatefulWidget {
  const EpocTosApp({
    super.key,
    required this.almacenamiento,
    required this.clasificador,
    required this.voz,
    required this.lanzador,
    this.detector = const DetectorTosPermisivo(),
    this.mostrarOnboarding = false,
    this.idiomaInicial = Idioma.es,
  });

  final Almacenamiento almacenamiento;
  final Clasificador clasificador;
  final Voz voz;
  final Lanzador lanzador;
  final DetectorTos detector;

  /// true la primera vez: se muestra la bienvenida antes del inicio.
  final bool mostrarOnboarding;
  final Idioma idiomaInicial;

  @override
  State<EpocTosApp> createState() => _EpocTosAppState();
}

class _EpocTosAppState extends State<EpocTosApp> {
  late final ControladorIdioma _idioma = ControladorIdioma(
    widget.idiomaInicial,
    alCambiar: (i) => widget.almacenamiento.guardarAjuste(Almacenamiento.claveIdioma, i.codigo),
  );

  @override
  void dispose() {
    _idioma.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inicio = Inicio(
      almacenamiento: widget.almacenamiento,
      clasificador: widget.clasificador,
      detector: widget.detector,
    );
    return Ambito(
      controlador: _idioma,
      voz: widget.voz,
      lanzador: widget.lanzador,
      child: MaterialApp(
        title: 'Tamizaje por tos',
        debugShowCheckedModeBanner: false,
        theme: construirTema(),
        home: widget.mostrarOnboarding
            ? Builder(
                builder: (context) => Onboarding(alTerminar: () async {
                  final nav = Navigator.of(context);
                  await widget.almacenamiento
                      .guardarAjuste(Almacenamiento.claveOnboarding, '1');
                  nav.pushReplacement(MaterialPageRoute(builder: (_) => inicio));
                }),
              )
            : inicio,
      ),
    );
  }
}
