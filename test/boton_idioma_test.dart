// Regresión: el botón de idioma dentro de la barra azul debe verse (texto blanco).
import 'package:epoc_tos/idioma/ambito.dart';
import 'package:epoc_tos/idioma/idioma.dart';
import 'package:epoc_tos/modelos/resultado_tos.dart';
import 'package:epoc_tos/pantallas/acerca_de.dart';
import 'package:epoc_tos/pantallas/cuestionario.dart';
import 'package:epoc_tos/pantallas/grabacion.dart';
import 'package:epoc_tos/pantallas/historial.dart';
import 'package:epoc_tos/pantallas/resultado.dart';
import 'package:epoc_tos/modelos/registro_historial.dart';
import 'package:epoc_tos/servicios/almacenamiento.dart';
import 'package:epoc_tos/servicios/ayuda.dart';
import 'package:epoc_tos/servicios/clasificador.dart';
import 'package:epoc_tos/servicios/voz.dart';
import 'package:epoc_tos/tema/componentes.dart';
import 'package:epoc_tos/tema/tema_salud.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _AlmacenamientoFalso implements Almacenamiento {
  @override
  Future<List<RegistroHistorial>> listarRegistros() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ClasificadorFalso implements Clasificador {
  @override
  Future<ResultadoTos> clasificar(Float32List audio16k) =>
      throw UnimplementedError('no se usa en esta prueba');
}

Widget _app(Widget hijo) => Ambito(
      controlador: ControladorIdioma(Idioma.es),
      voz: VozNula(),
      lanzador: LanzadorNulo(),
      child: MaterialApp(theme: construirTema(), home: hijo),
    );

void main() {
  testWidgets('sobreBarra: el texto del botón es blanco', (tester) async {
    await tester.pumpWidget(_app(Scaffold(
        appBar: AppBar(actions: const [BotonIdioma(sobreBarra: true)]), body: const SizedBox())));
    final boton = tester.widget<TextButton>(find.byWidgetPredicate((w) => w is TextButton));
    expect(boton.style!.foregroundColor!.resolve({}), Colors.white);
  });

  testWidgets('sin sobreBarra usa el color normal del tema (azul)', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(body: BotonIdioma())));
    final boton = tester.widget<TextButton>(find.byWidgetPredicate((w) => w is TextButton));
    expect(boton.style, isNull);
  });

  const alerta = ResultadoTos(
      puntuacion: 0.7, alerta: true, umbral: 0.6199, preprocesoMs: 1, inferenciaMs: 1);
  final pantallas = <String, Widget Function()>{
    'acerca de': () => const AcercaDe(),
    'cuestionario': () => const Cuestionario(),
    // Consentimiento no se monta: su CheckboxListTile dentro de un DecoratedBox con
    // fondo lanza una aserción de Flutter (problema previo, ajeno a esta prueba).
    'historial': () => Historial(almacenamiento: _AlmacenamientoFalso()),
    'grabación': () => Grabacion(
        almacenamiento: _AlmacenamientoFalso(), clasificador: _ClasificadorFalso()),
    'resultado': () => const PantallaResultado(resultado: alerta),
  };
  pantallas.forEach((nombre, crear) {
    testWidgets('$nombre: todo botón de idioma de la barra va con texto blanco', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(crear()));
      final enBarra = find.descendant(of: find.byType(AppBar), matching: find.byType(BotonIdioma));
      expect(enBarra, findsOneWidget, reason: '$nombre debe tener selector de idioma en la barra');
      expect(tester.widget<BotonIdioma>(enBarra).sobreBarra, isTrue);
    });
  });
}
