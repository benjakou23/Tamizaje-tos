import 'package:epoc_tos/idioma/ambito.dart';
import 'package:epoc_tos/idioma/idioma.dart';
import 'package:epoc_tos/idioma/textos_es.dart';
import 'package:epoc_tos/idioma/textos_qu.dart';
import 'package:epoc_tos/modelos/resultado_tos.dart';
import 'package:epoc_tos/pantallas/resultado.dart';
import 'package:epoc_tos/servicios/ayuda.dart';
import 'package:epoc_tos/servicios/voz.dart';
import 'package:epoc_tos/tema/componentes.dart';
import 'package:epoc_tos/tema/tema_salud.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Voz de prueba: registra lo que se le pide leer.
class VozFalsa implements Voz {
  VozFalsa([this.respuesta = ResultadoVoz.ok]);

  final ResultadoVoz respuesta;
  final ValueNotifier<bool> _h = ValueNotifier(false);
  final List<(String, Idioma)> leidos = [];
  int detenciones = 0;

  @override
  ValueListenable<bool> get hablando => _h;

  @override
  Future<ResultadoVoz> hablar(String texto, Idioma idioma) async {
    leidos.add((texto, idioma));
    _h.value = respuesta != ResultadoVoz.noDisponible;
    return respuesta;
  }

  @override
  Future<void> detener() async {
    detenciones++;
    _h.value = false;
  }
}

Widget _app(Widget hijo, Voz voz, {Idioma idioma = Idioma.es}) => Ambito(
      controlador: ControladorIdioma(idioma),
      voz: voz,
      lanzador: LanzadorNulo(),
      child: MaterialApp(theme: construirTema(), home: Scaffold(body: hijo)),
    );

void main() {
  group('candidatos de voz', () {
    test('español: voces en español, la peruana primero', () {
      final c = candidatosDeVoz(Idioma.es);
      expect(c.first, 'es-PE');
      expect(c.every((x) => x.startsWith('es')), isTrue);
    });

    test('quechua: primero voz quechua, luego voces en español', () {
      final c = candidatosDeVoz(Idioma.qu);
      expect(c.first, 'qu-PE');
      expect(c.contains('es-PE'), isTrue);
      expect(c.indexOf('qu-PE'), lessThan(c.indexOf('es-PE')));
    });

    test('esVozAproximada: solo si el quechua se lee con voz no quechua', () {
      expect(esVozAproximada(Idioma.qu, 'es-PE'), isTrue);
      expect(esVozAproximada(Idioma.qu, 'qu-PE'), isFalse);
      expect(esVozAproximada(Idioma.es, 'es-PE'), isFalse);
    });
  });

  group('BotonVoz', () {
    testWidgets('al tocar lee el texto en el idioma actual y cambia a "Detener voz"', (tester) async {
      final voz = VozFalsa();
      await tester.pumpWidget(_app(
          BotonVoz(etiquetaClave: 'voz.escuchar.grab', construirTexto: (c) => c.t('voz.guia.grab')),
          voz));
      expect(find.text('Escuchar instrucciones'), findsOneWidget);
      await tester.tap(find.byType(OutlinedButton));
      await tester.pump();
      expect(voz.leidos, [(textosEs['voz.guia.grab']!, Idioma.es)]);
      expect(find.text('Detener voz'), findsOneWidget);
    });

    testWidgets('un segundo toque detiene la voz', (tester) async {
      final voz = VozFalsa();
      await tester.pumpWidget(_app(
          BotonVoz(etiquetaClave: 'voz.escuchar.grab', construirTexto: (c) => c.t('voz.guia.grab')),
          voz));
      await tester.tap(find.byType(OutlinedButton));
      await tester.pump();
      await tester.tap(find.byType(OutlinedButton));
      await tester.pump();
      expect(voz.detenciones, 1);
      expect(voz.leidos.length, 1);
      expect(find.text('Escuchar instrucciones'), findsOneWidget);
    });

    testWidgets('en quechua usa el texto y la etiqueta en quechua', (tester) async {
      final voz = VozFalsa(ResultadoVoz.aproximada);
      await tester.pumpWidget(_app(
          BotonVoz(etiquetaClave: 'voz.escuchar.grab', construirTexto: (c) => c.t('voz.guia.grab')),
          voz,
          idioma: Idioma.qu));
      expect(find.text(textosQu['voz.escuchar.grab']!), findsOneWidget);
      await tester.tap(find.byType(OutlinedButton));
      await tester.pump();
      expect(voz.leidos.single, (textosQu['voz.guia.grab']!, Idioma.qu));
      // Aviso de voz aproximada.
      expect(find.text(textosQu['voz.aprox']!), findsOneWidget);
    });

    testWidgets('si no hay voz en el teléfono, avisa', (tester) async {
      await tester.pumpWidget(_app(
          BotonVoz(etiquetaClave: 'voz.escuchar.grab', construirTexto: (c) => 'x'),
          VozFalsa(ResultadoVoz.noDisponible)));
      await tester.tap(find.byType(OutlinedButton));
      await tester.pump();
      expect(find.text(textosEs['voz.nodisp']!), findsOneWidget);
    });

    testWidgets('al salir de la pantalla se detiene la voz', (tester) async {
      final voz = VozFalsa();
      await tester.pumpWidget(_app(
          BotonVoz(etiquetaClave: 'voz.escuchar.grab', construirTexto: (c) => 'x'), voz));
      await tester.pumpWidget(_app(const SizedBox(), voz));
      expect(voz.detenciones, greaterThanOrEqualTo(1));
    });
  });

  group('lectura del resultado', () {
    const alerta = ResultadoTos(
        puntuacion: 0.70, alerta: true, umbral: 0.6199, preprocesoMs: 1, inferenciaMs: 1);
    const sin = ResultadoTos(
        puntuacion: 0.40, alerta: false, umbral: 0.6199, preprocesoMs: 1, inferenciaMs: 1);

    Future<void> montar(WidgetTester t, ResultadoTos r, Voz v, Idioma i) async {
      t.view.physicalSize = const Size(1080, 2600);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(Ambito(
        controlador: ControladorIdioma(i),
        voz: v,
        lanzador: LanzadorNulo(),
        child: MaterialApp(theme: construirTema(), home: PantallaResultado(resultado: r)),
      ));
    }

    testWidgets('con alerta: lee categoría, mensaje y aviso fijo', (tester) async {
      final voz = VozFalsa();
      await montar(tester, alerta, voz, Idioma.es);
      await tester.ensureVisible(find.text('Escuchar resultado'));
      await tester.tap(find.text('Escuchar resultado'));
      await tester.pump();
      final texto = voz.leidos.single.$1;
      expect(texto, contains('Posible anomalía respiratoria'));
      expect(texto, contains(textosEs['res.msg.alerta']!));
      expect(texto, contains(mensajeOrientativo));
    });

    testWidgets('sin alerta: lee que no descarta ninguna enfermedad', (tester) async {
      final voz = VozFalsa();
      await montar(tester, sin, voz, Idioma.es);
      await tester.ensureVisible(find.text('Escuchar resultado'));
      await tester.tap(find.text('Escuchar resultado'));
      await tester.pump();
      final texto = voz.leidos.single.$1;
      expect(texto, contains('Sin patrón de alerta'));
      expect(texto, contains('no descarta ninguna enfermedad'));
    });

    testWidgets('en quechua lee el texto en quechua', (tester) async {
      final voz = VozFalsa(ResultadoVoz.aproximada);
      await montar(tester, alerta, voz, Idioma.qu);
      await tester.ensureVisible(find.text(textosQu['voz.escuchar.res']!));
      await tester.tap(find.text(textosQu['voz.escuchar.res']!));
      await tester.pump();
      expect(voz.leidos.single.$2, Idioma.qu);
      expect(voz.leidos.single.$1, contains(textosQu['cat.posibleAnomalia']!));
    });
  });
}
