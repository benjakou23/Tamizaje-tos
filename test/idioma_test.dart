import 'package:epoc_tos/idioma/ambito.dart';
import 'package:epoc_tos/idioma/idioma.dart';
import 'package:epoc_tos/idioma/textos_es.dart';
import 'package:epoc_tos/idioma/textos_qu.dart';
import 'package:epoc_tos/modelos/resultado_tos.dart';
import 'package:epoc_tos/pantallas/acerca_de.dart';
import 'package:epoc_tos/pantallas/onboarding.dart';
import 'package:epoc_tos/servicios/ayuda.dart';
import 'package:epoc_tos/servicios/voz.dart';
import 'package:epoc_tos/tema/componentes.dart';
import 'package:epoc_tos/tema/tema_salud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final _marcador = RegExp(r'\{(\w+)\}');

Set<String> _marcadores(String s) => _marcador.allMatches(s).map((m) => m.group(1)!).toSet();

Widget _app(Widget hijo, {Idioma idioma = Idioma.es, ControladorIdioma? controlador}) {
  return Ambito(
    controlador: controlador ?? ControladorIdioma(idioma),
    voz: VozNula(),
    lanzador: LanzadorNulo(),
    child: MaterialApp(theme: construirTema(), home: hijo),
  );
}

void main() {
  group('textos', () {
    test('quechua y español tienen exactamente las mismas claves', () {
      expect(textosQu.keys.toSet(), textosEs.keys.toSet());
    });

    test('ningún texto está vacío', () {
      for (final mapa in [textosEs, textosQu]) {
        mapa.forEach((k, v) => expect(v.trim(), isNotEmpty, reason: k));
      }
    });

    test('los marcadores {x} coinciden entre idiomas en cada clave', () {
      textosEs.forEach((k, v) => expect(_marcadores(textosQu[k]!), _marcadores(v), reason: k));
    });

    test('el mensaje fijo y las categorías están en español exactamente', () {
      expect(textosEs['aviso'], 'Resultado orientativo. No reemplaza una evaluación médica.');
      expect(textosEs['cat.posibleAnomalia'], 'Posible anomalía respiratoria');
      expect(textosEs['cat.sinPatronDeAlerta'], 'Sin patrón de alerta');
    });

    test('hay una clave de categoría por cada valor del enum', () {
      for (final c in CategoriaResultado.values) {
        expect(textosEs.containsKey('cat.${c.name}'), isTrue, reason: c.name);
        expect(textosQu.containsKey('cat.${c.name}'), isTrue, reason: c.name);
      }
    });

    test('t(): reemplaza argumentos, cae al español y luego a la clave', () {
      const es = Textos(Idioma.es);
      expect(es.t('res.puntuacion', {'p': '0.81', 'u': '0.62'}),
          'Puntuación del modelo: 0.81 (umbral 0.62)');
      expect(es.t('clave.que.no.existe'), 'clave.que.no.existe');
      const qu = Textos(Idioma.qu);
      expect(qu.t('res.puntuacion', {'p': '0.81', 'u': '0.62'}), contains('0.81'));
      expect(qu.t('clave.que.no.existe'), 'clave.que.no.existe');
    });

    test('los textos en quechua no son copia del español (salvo técnicos y nombres propios)', () {
      // Estos coinciden a propósito: tiempos técnicos, número de versión, el nombre
      // propio "Infosalud" y la plantilla de lectura del resultado.
      const permitidos = {
        'res.tiempos',
        'hist.chip.pre',
        'hist.chip.inf',
        'acerca.version',
        'centro.infosalud',
        'voz.resultado',
      };
      final iguales = {
        for (final k in textosEs.keys)
          if (textosQu[k] == textosEs[k]) k
      };
      expect(iguales.difference(permitidos), isEmpty,
          reason: 'sin traducir: ${iguales.difference(permitidos)}');
    });

    test('la traducción al quechua está declarada como borrador', () {
      // Si alguien la marca como revisada, que sea una decisión consciente.
      expect(traduccionQuechuaRevisada, isFalse);
    });

    test('Idioma.deCodigo es tolerante', () {
      expect(Idioma.deCodigo('qu'), Idioma.qu);
      expect(Idioma.deCodigo('es'), Idioma.es);
      expect(Idioma.deCodigo(null), Idioma.es);
      expect(Idioma.deCodigo('xx'), Idioma.es);
    });
  });

  group('controlador', () {
    test('cambia el idioma, avisa y llama a alCambiar solo si hay cambio', () {
      final guardados = <Idioma>[];
      var avisos = 0;
      final c = ControladorIdioma(Idioma.es, alCambiar: guardados.add)..addListener(() => avisos++);
      c.cambiar(Idioma.es);
      expect(avisos, 0);
      expect(guardados, isEmpty);
      c.cambiar(Idioma.qu);
      expect(c.idioma, Idioma.qu);
      expect(avisos, 1);
      expect(guardados, [Idioma.qu]);
    });
  });

  group('pantallas en dos idiomas', () {
    Future<void> montar(WidgetTester tester, Widget w, {Idioma idioma = Idioma.es, ControladorIdioma? c}) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(w, idioma: idioma, controlador: c));
      await tester.pump();
    }

    testWidgets('bienvenida en quechua muestra el botón y el texto en quechua', (tester) async {
      await montar(tester, Onboarding(alTerminar: () {}), idioma: Idioma.qu);
      expect(find.text(textosQu['onb.siguiente']!), findsOneWidget);
      expect(find.text(textosQu['onb.omitir']!), findsOneWidget);
      expect(find.text(textosEs['onb.siguiente']!), findsNothing);
    });

    testWidgets('al elegir quechua en el selector, la pantalla cambia sin recargar', (tester) async {
      final c = ControladorIdioma(Idioma.es);
      await montar(tester, Onboarding(alTerminar: () {}), c: c);
      expect(find.text('Siguiente'), findsOneWidget);
      await tester.tap(find.byType(BotonIdioma));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Idioma.qu.nombre));
      await tester.pumpAndSettle();
      expect(c.idioma, Idioma.qu);
      expect(find.text(textosQu['onb.siguiente']!), findsOneWidget);
      expect(find.text('Siguiente'), findsNothing);
    });

    testWidgets('Acerca de muestra el aviso de borrador del quechua y la versión', (tester) async {
      await montar(tester, const AcercaDe());
      expect(find.text(textosEs['acerca.traduccion']!), findsOneWidget);
      await montar(tester, const AcercaDe(), idioma: Idioma.qu);
      expect(find.text(textosQu['acerca.traduccion']!), findsOneWidget);
    });

    testWidgets('el aviso fijo se ve en ambos idiomas en Acerca de', (tester) async {
      await montar(tester, const AcercaDe());
      expect(find.text(textosEs['aviso']!), findsOneWidget);
      await montar(tester, const AcercaDe(), idioma: Idioma.qu);
      expect(find.text(textosQu['aviso']!), findsOneWidget);
    });
  });
}
