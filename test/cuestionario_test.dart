import 'package:epoc_tos/idioma/ambito.dart';
import 'package:epoc_tos/idioma/idioma.dart';
import 'package:epoc_tos/idioma/textos_es.dart';
import 'package:epoc_tos/idioma/textos_qu.dart';
import 'package:epoc_tos/modelos/cuestionario.dart';
import 'package:epoc_tos/modelos/resultado_tos.dart';
import 'package:epoc_tos/pantallas/cuestionario.dart';
import 'package:epoc_tos/pantallas/resultado.dart';
import 'package:epoc_tos/servicios/ayuda.dart';
import 'package:epoc_tos/servicios/voz.dart';
import 'package:epoc_tos/tema/tema_salud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _es = Textos(Idioma.es);
const _qu = Textos(Idioma.qu);

Widget _app(Widget hijo, {Idioma idioma = Idioma.es}) => Ambito(
      controlador: ControladorIdioma(idioma),
      voz: VozNula(),
      lanzador: LanzadorNulo(),
      child: MaterialApp(theme: construirTema(), home: hijo),
    );

/// Pantalla que abre el cuestionario y guarda lo que devuelve.
class _Anfitrion extends StatefulWidget {
  const _Anfitrion(this.alTerminar);

  final void Function(RespuestasCuestionario?) alTerminar;

  @override
  State<_Anfitrion> createState() => _AnfitrionState();
}

class _AnfitrionState extends State<_Anfitrion> {
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () async {
              final r = await Navigator.of(context).push<RespuestasCuestionario>(
                  MaterialPageRoute(builder: (_) => const Cuestionario()));
              widget.alTerminar(r);
            },
            child: const Text('abrir'),
          ),
        ),
      );
}

/// Se desplaza hasta el texto y lo toca (la lista es más larga que la pantalla).
Future<void> _tocar(WidgetTester t, String texto) async {
  if (find.text(texto).evaluate().isEmpty) {
    await t.scrollUntilVisible(find.text(texto), 200,
        scrollable: find.byType(Scrollable).first);
  }
  await t.ensureVisible(find.text(texto));
  await t.pump();
  await t.tap(find.text(texto));
  await t.pump();
}

void _pantallaGrande(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 3200);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

void main() {
  group('RespuestasCuestionario', () {
    test('vacío: sin respuestas ni señales de alarma', () {
      const r = RespuestasCuestionario();
      expect(r.tieneRespuestas, isFalse);
      expect(r.senalesDeAlarma, isFalse);
      expect(r.resumen(_es), isEmpty);
    });

    test('los tres síntomas de alarma activan la señal; los demás no', () {
      for (final s in Sintoma.values) {
        final r = RespuestasCuestionario(sintomas: {s});
        expect(r.senalesDeAlarma, RespuestasCuestionario.sintomasDeAlarma.contains(s), reason: s.name);
      }
      expect(RespuestasCuestionario.sintomasDeAlarma,
          {Sintoma.faltaAire, Sintoma.dolorPecho, Sintoma.sangre});
    });

    test('cualquier respuesta cuenta como respuesta', () {
      expect(const RespuestasCuestionario(edad: RangoEdad.de30a39).tieneRespuestas, isTrue);
      expect(const RespuestasCuestionario(sintomas: {Sintoma.fiebre}).tieneRespuestas, isTrue);
    });

    test('resumen en español: líneas "Pregunta: respuesta" en orden', () {
      const r = RespuestasCuestionario(
        edad: RangoEdad.de40a49,
        tabaquismo: Tabaquismo.exFumador,
        humoLena: HumoLena.aDiario,
        duracionTos: DuracionTos.de3a8Semanas,
        sintomas: {Sintoma.flema, Sintoma.faltaAire},
      );
      expect(r.resumen(_es), [
        'Edad: 40 a 49 años',
        'Tabaco: Fumé antes, pero ya no',
        'Humo de leña: A diario',
        'Tos desde: De 3 a 8 semanas',
        'Síntomas: Falta de aire o dificultad para respirar, Tos con flema',
      ]);
    });

    test('resumen omite "Prefiero no responder"', () {
      const r = RespuestasCuestionario(
          tabaquismo: Tabaquismo.noResponde, humoLena: HumoLena.noResponde, edad: RangoEdad.de18a29);
      expect(r.resumen(_es), ['Edad: 18 a 29 años']);
    });

    test('resumen en quechua usa los textos en quechua', () {
      const r = RespuestasCuestionario(duracionTos: DuracionTos.masDe8Semanas);
      expect(r.resumen(_qu), ['${textosQu['q.tos.lbl']}: ${textosQu['q.tos.masDe8Semanas']}']);
    });

    test('cada opción tiene texto en español y en quechua', () {
      final claves = [
        for (final v in RangoEdad.values) 'q.edad.${v.name}',
        for (final v in Tabaquismo.values) 'q.tab.${v.name}',
        for (final v in HumoLena.values) 'q.lena.${v.name}',
        for (final v in DuracionTos.values) 'q.tos.${v.name}',
        for (final v in Sintoma.values) 'q.sint.${v.name}',
        'q.edad.p', 'q.tab.p', 'q.lena.p', 'q.tos.p', 'q.sint.p',
      ];
      for (final k in claves) {
        expect(textosEs.containsKey(k), isTrue, reason: 'es $k');
        expect(textosQu.containsKey(k), isTrue, reason: 'qu $k');
      }
    });

    test('la redacción no usa palabras prohibidas ("riesgo", "sano")', () {
      for (final mapa in [textosEs, textosQu]) {
        mapa.forEach((k, v) {
          if (!k.startsWith('q.')) return;
          expect(v.toLowerCase(), isNot(contains('riesgo')), reason: k);
          expect(RegExp(r'\bsan[oa]s?\b').hasMatch(v.toLowerCase()), isFalse, reason: k);
        });
      }
    });
  });

  group('pantalla Cuestionario', () {
    testWidgets('Continuar devuelve lo marcado', (tester) async {
      _pantallaGrande(tester);
      RespuestasCuestionario? r;
      await tester.pumpWidget(_app(_Anfitrion((x) => r = x)));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();

      await _tocar(tester, '30 a 39 años');
      await _tocar(tester, 'Nunca he fumado');
      await _tocar(tester, 'A veces');
      await _tocar(tester, 'Más de 8 semanas');
      await _tocar(tester, 'Fiebre');
      await _tocar(tester, 'Dolor en el pecho');
      await tester.pump();
      await _tocar(tester, 'Continuar a la grabación');
      await tester.pumpAndSettle();

      expect(r, isNotNull);
      expect(r!.edad, RangoEdad.de30a39);
      expect(r!.tabaquismo, Tabaquismo.nunca);
      expect(r!.humoLena, HumoLena.aVeces);
      expect(r!.duracionTos, DuracionTos.masDe8Semanas);
      expect(r!.sintomas, {Sintoma.fiebre, Sintoma.dolorPecho});
      expect(r!.senalesDeAlarma, isTrue);
    });

    testWidgets('tocar de nuevo una opción única la desmarca', (tester) async {
      _pantallaGrande(tester);
      RespuestasCuestionario? r;
      await tester.pumpWidget(_app(_Anfitrion((x) => r = x)));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await _tocar(tester, 'A diario');
      await tester.pump();
      await _tocar(tester, 'A diario');
      await tester.pump();
      await _tocar(tester, 'Continuar a la grabación');
      await tester.pumpAndSettle();
      expect(r!.humoLena, isNull);
      expect(r!.tieneRespuestas, isFalse);
    });

    testWidgets('Omitir devuelve un cuestionario vacío (no null)', (tester) async {
      _pantallaGrande(tester);
      RespuestasCuestionario? r;
      var terminado = false;
      await tester.pumpWidget(_app(_Anfitrion((x) {
        r = x;
        terminado = true;
      })));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await _tocar(tester, '30 a 39 años');
      await _tocar(tester, 'Omitir cuestionario');
      await tester.pumpAndSettle();
      expect(terminado, isTrue);
      expect(r, isNotNull);
      expect(r!.tieneRespuestas, isFalse, reason: 'omitir descarta lo marcado');
    });

    testWidgets('volver atrás devuelve null (cancela el análisis)', (tester) async {
      _pantallaGrande(tester);
      RespuestasCuestionario? r = const RespuestasCuestionario();
      var terminado = false;
      await tester.pumpWidget(_app(_Anfitrion((x) {
        r = x;
        terminado = true;
      })));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(terminado, isTrue);
      expect(r, isNull);
    });

    testWidgets('las etiquetas de las fichas pueden saltar de línea (no se cortan)', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_app(const Cuestionario()));
      final etiquetas = <Text>[
        ...tester.widgetList<Text>(find.descendant(
            of: find.byType(ChoiceChip), matching: find.byType(Text))),
        ...tester.widgetList<Text>(find.descendant(
            of: find.byType(FilterChip), matching: find.byType(Text))),
      ];
      // Las fichas de abajo no están construidas hasta desplazarse; con las visibles basta.
      expect(etiquetas, isNotEmpty);
      for (final etiqueta in etiquetas) {
        expect(etiqueta.softWrap, isTrue, reason: '${etiqueta.data} debe poder saltar de línea');
        expect(etiqueta.maxLines, 2, reason: etiqueta.data);
      }
    });

    testWidgets('el síntoma más largo, marcado, no desborda a 320 dp con letra grande', (tester) async {
      tester.view.physicalSize = const Size(320 * 3, 780 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(Ambito(
        controlador: ControladorIdioma(Idioma.es),
        voz: VozNula(),
        lanzador: LanzadorNulo(),
        child: MaterialApp(
          theme: construirTema(),
          builder: (c, h) => MediaQuery(
              data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(1.3)), child: h!),
          home: const Cuestionario(),
        ),
      ));
      await _tocar(tester, 'Falta de aire o dificultad para respirar');
      expect(tester.takeException(), isNull);
    });

    testWidgets('dice que es opcional y que no se guarda ni cambia el resultado', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_app(const Cuestionario()));
      expect(find.text(textosEs['q.intro']!), findsOneWidget);
      expect(textosEs['q.intro'], contains('opcional'));
      expect(textosEs['q.intro'], contains('no se guardan ni se envían'));
      expect(textosEs['q.intro'], contains('no cambian la puntuación ni la categoría'));
    });

    testWidgets('en quechua se ve en quechua', (tester) async {
      _pantallaGrande(tester);
      await tester.pumpWidget(_app(const Cuestionario(), idioma: Idioma.qu));
      expect(find.text(textosQu['q.continuar']!), findsOneWidget);
      expect(find.text(textosQu['q.edad.de18a29']!), findsOneWidget);
    });
  });

  group('resultado con cuestionario', () {
    const modelo = ResultadoTos(
        puntuacion: 0.55, alerta: false, umbral: 0.6199, preprocesoMs: 1, inferenciaMs: 1);

    Future<void> montar(WidgetTester t, RespuestasCuestionario? r) async {
      _pantallaGrande(t);
      await t.pumpWidget(_app(PantallaResultado(resultado: modelo, respuestas: r)));
    }

    testWidgets('sin cuestionario no aparece la tarjeta', (tester) async {
      await montar(tester, null);
      expect(find.text(textosEs['q.res.titulo']!), findsNothing);
    });

    testWidgets('cuestionario vacío (omitido) no aparece la tarjeta', (tester) async {
      await montar(tester, const RespuestasCuestionario());
      expect(find.text(textosEs['q.res.titulo']!), findsNothing);
    });

    testWidgets('con respuestas: muestra el resumen y la aclaración', (tester) async {
      await montar(tester, const RespuestasCuestionario(edad: RangoEdad.de50a59, duracionTos: DuracionTos.sinTos));
      expect(find.text(textosEs['q.res.titulo']!), findsOneWidget);
      expect(find.text('Edad: 50 a 59 años'), findsOneWidget);
      expect(find.text('Tos desde: No tengo tos'), findsOneWidget);
      expect(find.text(textosEs['q.res.aviso']!), findsOneWidget);
      expect(find.text(textosEs['q.res.alarma']!), findsNothing);
    });

    testWidgets('con síntomas de alarma: recomienda consultar sin esperar', (tester) async {
      await montar(tester, const RespuestasCuestionario(sintomas: {Sintoma.sangre}));
      expect(find.text(textosEs['q.res.alarma']!), findsOneWidget);
    });

    testWidgets('NO cambia la categoría ni la puntuación del modelo', (tester) async {
      await montar(tester, null);
      final sin = [
        find.text('Sin patrón de alerta').evaluate().length,
        find.text('Puntuación del modelo: 0.55 (umbral 0.62)').evaluate().length,
        find.text('Posible anomalía respiratoria').evaluate().length,
      ];
      await montar(tester, const RespuestasCuestionario(
        edad: RangoEdad.de60omas,
        tabaquismo: Tabaquismo.actual,
        humoLena: HumoLena.aDiario,
        duracionTos: DuracionTos.masDe8Semanas,
        sintomas: {Sintoma.faltaAire, Sintoma.sangre, Sintoma.dolorPecho},
      ));
      final con = [
        find.text('Sin patrón de alerta').evaluate().length,
        find.text('Puntuación del modelo: 0.55 (umbral 0.62)').evaluate().length,
        find.text('Posible anomalía respiratoria').evaluate().length,
      ];
      expect(sin, [1, 1, 0]);
      expect(con, sin, reason: 'las respuestas no deben alterar el resultado del modelo');
    });
  });
}
