import 'dart:math' as math;

import 'package:epoc_tos/modelos/resultado_tos.dart';
import 'package:epoc_tos/pantallas/resultado.dart';
import 'package:epoc_tos/tema/componentes.dart';
import 'package:epoc_tos/tema/tema_salud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _lum(Color c) {
  double f(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double contraste(Color a, Color b) {
  final la = _lum(a), lb = _lum(b);
  final claro = math.max(la, lb), oscuro = math.min(la, lb);
  return (claro + 0.05) / (oscuro + 0.05);
}

void main() {
  group('contraste WCAG AA (≥ 4.5:1) de los pares de color usados', () {
    final pares = <String, (Color, Color)>{
      'texto sobre fondo': (ColoresSalud.texto, ColoresSalud.fondo),
      'texto sobre tarjeta': (ColoresSalud.texto, ColoresSalud.tarjeta),
      'texto suave sobre fondo': (ColoresSalud.textoSuave, ColoresSalud.fondo),
      'texto suave sobre tarjeta': (ColoresSalud.textoSuave, ColoresSalud.tarjeta),
      'blanco sobre primario (botones)': (Colors.white, ColoresSalud.primario),
      'blanco sobre secundario': (Colors.white, ColoresSalud.secundario),
      'primario sobre tarjeta (botón borde)': (ColoresSalud.primario, ColoresSalud.tarjeta),
      'sobre contenedor primario': (ColoresSalud.sobrePrimarioContenedor, ColoresSalud.primarioContenedor),
      'sobre contenedor de alerta': (ColoresSalud.sobreAlertaContenedor, ColoresSalud.alertaContenedor),
      'sobre contenedor sin alerta': (ColoresSalud.sobreSinAlertaContenedor, ColoresSalud.sinAlertaContenedor),
      'blanco sobre acento de alerta (icono)': (Colors.white, ColoresSalud.alerta),
      'blanco sobre acento sin alerta (icono)': (Colors.white, ColoresSalud.sinAlerta),
      'error sobre tarjeta': (ColoresSalud.error, ColoresSalud.tarjeta),
      'blanco sobre texto (snackbar)': (Colors.white, ColoresSalud.texto),
    };
    pares.forEach((nombre, par) {
      test(nombre, () {
        final r = contraste(par.$1, par.$2);
        expect(r, greaterThanOrEqualTo(4.5), reason: 'contraste ${r.toStringAsFixed(2)}');
      });
    });
  });

  test('la función de contraste da 21:1 para negro sobre blanco', () {
    expect(contraste(Colors.black, Colors.white), closeTo(21, 0.01));
  });

  group('tema', () {
    final tema = construirTema();

    test('Material 3, fondo y color primario de la paleta de salud', () {
      expect(tema.useMaterial3, isTrue);
      expect(tema.scaffoldBackgroundColor, ColoresSalud.fondo);
      expect(tema.colorScheme.primary, ColoresSalud.primario);
    });

    test('botones de al menos 48 dp (accesibles) y de 56 dp de alto', () {
      final f = tema.filledButtonTheme.style!.minimumSize!.resolve({})!;
      final o = tema.outlinedButtonTheme.style!.minimumSize!.resolve({})!;
      expect(f.height, MedidasSalud.alturaBoton);
      expect(o.height, MedidasSalud.alturaBoton);
      expect(MedidasSalud.alturaBoton, greaterThanOrEqualTo(48));
    });

    test('texto de cuerpo de 16 sp con interlineado cómodo', () {
      expect(tema.textTheme.bodyLarge!.fontSize, 16);
      expect(tema.textTheme.bodyLarge!.height, greaterThanOrEqualTo(1.4));
    });
  });

  group('regresión: textos visibles (el color nunca queda sin definir)', () {
    final tema = construirTema();

    test('todos los estilos de texto del tema tienen color', () {
      final t = tema.textTheme;
      final estilos = {
        'displayMedium': t.displayMedium,
        'headlineMedium': t.headlineMedium,
        'titleLarge': t.titleLarge,
        'titleMedium': t.titleMedium,
        'titleSmall': t.titleSmall,
        'bodyLarge': t.bodyLarge,
        'bodyMedium': t.bodyMedium,
        'bodySmall': t.bodySmall,
        'labelLarge': t.labelLarge,
      };
      estilos.forEach((nombre, e) {
        expect(e, isNotNull, reason: nombre);
        expect(e!.color, isNotNull, reason: '$nombre no tiene color');
        expect(e.color, isNot(Colors.white), reason: '$nombre es blanco sobre fondo claro');
      });
    });

    test('el título de la barra superior es blanco sobre azul', () {
      expect(tema.appBarTheme.backgroundColor, ColoresSalud.primario);
      expect(tema.appBarTheme.titleTextStyle!.color, Colors.white);
    });

    testWidgets('texto dentro de una tarjeta se pinta con color oscuro (no blanco)', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: tema,
        home: Scaffold(
          body: Builder(
            builder: (context) => TarjetaSeccion(
              titulo: 'Titulo de prueba',
              icono: Icons.info_outline,
              child: Text('Cuerpo de prueba', style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
        ),
      ));
      final cuerpo = tester.widget<Text>(find.text('Cuerpo de prueba'));
      expect(cuerpo.style!.color, ColoresSalud.texto);
      // Un Text sin estilo propio dentro de una Card hereda un color visible.
      await tester.pumpWidget(MaterialApp(
        theme: tema,
        home: const Scaffold(body: Card(child: Text('Heredado'))),
      ));
      final heredado = DefaultTextStyle.of(tester.element(find.text('Heredado'))).style.color;
      expect(heredado, isNot(Colors.white));
    });
  });

  group('categorías', () {
    test('cada categoría tiene su propio estilo', () {
      final a = EstiloCategoria.de(CategoriaResultado.posibleAnomalia);
      final b = EstiloCategoria.de(CategoriaResultado.sinPatronDeAlerta);
      expect(a.fondo, isNot(b.fondo));
      expect(a.icono, isNot(b.icono));
    });
  });

  group('pantalla de resultado', () {
    Widget app(ResultadoTos r) =>
        MaterialApp(theme: construirTema(), home: PantallaResultado(resultado: r));

    const conAlerta = ResultadoTos(
        puntuacion: 0.70, alerta: true, umbral: 0.6199, preprocesoMs: 120, inferenciaMs: 8);
    const sinAlerta = ResultadoTos(
        puntuacion: 0.41, alerta: false, umbral: 0.6199, preprocesoMs: 110, inferenciaMs: 7);

    testWidgets('con alerta: categoría, puntuación con umbral, nota y mensaje fijo', (tester) async {
      await tester.pumpWidget(app(conAlerta));
      expect(find.text('Posible anomalía respiratoria'), findsOneWidget);
      expect(find.text('Puntuación del modelo: 0.70 (umbral 0.62)'), findsOneWidget);
      expect(find.textContaining('NO es una probabilidad de enfermedad'), findsOneWidget);
      expect(find.text(mensajeOrientativo), findsOneWidget);
      expect(find.textContaining('consultar a un profesional de la salud'), findsOneWidget);
      expect(find.byType(MedidorPuntuacion), findsOneWidget);
      expect(find.text('Volver al inicio'), findsOneWidget);
    });

    testWidgets('sin alerta: aclara que no descarta ninguna enfermedad', (tester) async {
      await tester.pumpWidget(app(sinAlerta));
      expect(find.text('Sin patrón de alerta'), findsOneWidget);
      expect(find.textContaining('no descarta ninguna enfermedad'), findsOneWidget);
      expect(find.text('Puntuación del modelo: 0.41 (umbral 0.62)'), findsOneWidget);
      expect(find.text('Posible anomalía respiratoria'), findsNothing);
    });

    testWidgets('no usa las palabras "confianza" ni "probabilidad" como nombre de la puntuación',
        (tester) async {
      await tester.pumpWidget(app(conAlerta));
      expect(find.textContaining('Confianza'), findsNothing);
      expect(find.textContaining('confianza'), findsNothing);
      expect(find.textContaining('Probabilidad:'), findsNothing);
    });
  });

  testWidgets('MedidorPuntuacion se dibuja con valores extremos sin fallar', (tester) async {
    for (final (p, u) in [(0.0, 0.62), (1.0, 0.62), (1.7, 0.62), (-0.3, 1.2)]) {
      await tester.pumpWidget(MaterialApp(
        theme: construirTema(),
        home: Scaffold(
            body: MedidorPuntuacion(puntuacion: p, umbral: u, color: ColoresSalud.alerta)),
      ));
      expect(tester.takeException(), isNull);
    }
  });

  group('FichaOpcion', () {
    Widget app(Widget hijo, {double ancho = 200}) => MaterialApp(
        theme: construirTema(),
        home: Scaffold(body: Center(child: SizedBox(width: ancho, child: hijo))));
    const largo = 'Falta de aire o dificultad para respirar';

    testWidgets('con texto largo en un espacio angosto la ficha crece y no desborda',
        (tester) async {
      await tester.pumpWidget(app(
          const Wrap(children: [FichaOpcion(texto: largo, marcada: true, alTocar: _nada)])));
      expect(tester.takeException(), isNull);
      final alto = tester.getSize(find.byType(FichaOpcion)).height;
      expect(alto, greaterThanOrEqualTo(48));
    });

    testWidgets('el alto crece con más texto y siempre mide 48 dp como mínimo', (tester) async {
      await tester.pumpWidget(app(
          const Wrap(children: [FichaOpcion(texto: 'Sí', marcada: false, alTocar: _nada)])));
      expect(tester.getSize(find.byType(FichaOpcion)).height, greaterThanOrEqualTo(48));
      await tester.pumpWidget(app(const Wrap(
          children: [FichaOpcion(texto: largo + largo + largo, marcada: false, alTocar: _nada)])));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(FichaOpcion)).height, greaterThan(48));
    });

    testWidgets('marcada muestra la verificación; sin marcar, no', (tester) async {
      await tester.pumpWidget(app(const FichaOpcion(texto: 'A', marcada: true, alTocar: _nada)));
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.pumpWidget(app(const FichaOpcion(texto: 'A', marcada: false, alTocar: _nada)));
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('avisa al tocarla', (tester) async {
      var toques = 0;
      await tester.pumpWidget(
          app(FichaOpcion(texto: 'A', marcada: false, alTocar: () => toques++)));
      await tester.tap(find.byType(FichaOpcion));
      expect(toques, 1);
    });

    test('texto marcado sobre su fondo cumple contraste AA', () {
      expect(contraste(ColoresSalud.sobreSinAlertaContenedor, ColoresSalud.sinAlertaContenedor),
          greaterThanOrEqualTo(4.5));
      expect(contraste(ColoresSalud.texto, ColoresSalud.fondo), greaterThanOrEqualTo(4.5));
    });
  });
}

void _nada() {}
