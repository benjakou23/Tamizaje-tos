import 'package:epoc_tos/idioma/ambito.dart';
import 'package:epoc_tos/idioma/idioma.dart';
import 'package:epoc_tos/idioma/textos_es.dart';
import 'package:epoc_tos/idioma/textos_qu.dart';
import 'package:epoc_tos/pantallas/centro_salud.dart';
import 'package:epoc_tos/servicios/ayuda.dart';
import 'package:epoc_tos/servicios/voz.dart';
import 'package:epoc_tos/tema/tema_salud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lanzador de prueba: registra los intentos y responde según [acepta].
class LanzadorFalso implements Lanzador {
  LanzadorFalso(this.acepta);

  final bool Function(Uri) acepta;
  final List<Uri> intentos = [];

  @override
  Future<bool> abrir(Uri uri) async {
    intentos.add(uri);
    return acepta(uri);
  }
}

Future<void> _montar(WidgetTester t, Lanzador l, {Idioma idioma = Idioma.es}) async {
  t.view.physicalSize = const Size(1080, 2600);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(Ambito(
    controlador: ControladorIdioma(idioma),
    voz: VozNula(),
    lanzador: l,
    child: MaterialApp(theme: construirTema(), home: const CentroSalud()),
  ));
}

void main() {
  group('direcciones', () {
    test('mapa: esquema geo con la búsqueda codificada', () {
      expect(uriMapaGeo().toString(), 'geo:0,0?q=centro%20de%20salud');
      expect(uriMapaGeo().scheme, 'geo');
    });

    test('mapa web: https de Google Maps con la misma búsqueda', () {
      final u = uriMapaWeb();
      expect(u.scheme, 'https');
      expect(u.host, 'www.google.com');
      expect(u.queryParameters['query'], busquedaCentroDeSalud);
    });

    test('llamar: esquema tel con el número', () {
      expect(uriLlamar('106').toString(), 'tel:106');
    });

    test('hay líneas de ayuda con número de solo dígitos y clave de texto existente', () {
      expect(lineasDeAyuda, isNotEmpty);
      for (final l in lineasDeAyuda) {
        expect(RegExp(r'^\d{3,}$').hasMatch(l.numero), isTrue, reason: l.numero);
        expect(textosEs.containsKey(l.claveNombre), isTrue);
        expect(textosQu.containsKey(l.claveNombre), isTrue);
      }
    });

    test('no se inventan establecimientos: el código no contiene teléfonos de centros', () {
      // Los únicos números en ayuda.dart son las líneas de ayuda declaradas.
      expect(lineasDeAyuda.map((l) => l.numero).toSet(), {'106', '113'});
    });
  });

  group('abrirMapaCentros', () {
    test('si abre la app de mapas, no usa el navegador', () async {
      final l = LanzadorFalso((u) => u.scheme == 'geo');
      expect(await abrirMapaCentros(l), isTrue);
      expect(l.intentos.map((u) => u.scheme), ['geo']);
    });

    test('si no hay app de mapas, prueba el navegador', () async {
      final l = LanzadorFalso((u) => u.scheme == 'https');
      expect(await abrirMapaCentros(l), isTrue);
      expect(l.intentos.map((u) => u.scheme), ['geo', 'https']);
    });

    test('si nada abre, devuelve false', () async {
      final l = LanzadorFalso((_) => false);
      expect(await abrirMapaCentros(l), isFalse);
      expect(l.intentos.length, 2);
    });
  });

  group('pantalla Centro de salud', () {
    testWidgets('muestra el botón de mapas, las líneas de ayuda y el aviso fijo', (tester) async {
      await _montar(tester, LanzadorFalso((_) => true));
      expect(find.text(textosEs['centro.buscar']!), findsOneWidget);
      expect(find.text('106'), findsOneWidget);
      expect(find.text('113'), findsOneWidget);
      expect(find.text(textosEs['centro.privacidad']!), findsOneWidget);
      expect(find.text(textosEs['aviso']!), findsOneWidget);
    });

    testWidgets('tocar "Buscar" abre el mapa', (tester) async {
      final l = LanzadorFalso((_) => true);
      await _montar(tester, l);
      await tester.tap(find.text(textosEs['centro.buscar']!));
      await tester.pump();
      expect(l.intentos.single, uriMapaGeo());
    });

    testWidgets('tocar "Llamar" abre el marcador con el número de esa línea', (tester) async {
      final l = LanzadorFalso((_) => true);
      await _montar(tester, l);
      await tester.tap(find.text(textosEs['centro.llamar']!).first);
      await tester.pump();
      expect(l.intentos.single, uriLlamar(lineasDeAyuda.first.numero));
    });

    testWidgets('si no se puede abrir, muestra el aviso de error', (tester) async {
      await _montar(tester, LanzadorFalso((_) => false));
      await tester.tap(find.text(textosEs['centro.buscar']!));
      await tester.pump();
      expect(find.text(textosEs['centro.error']!), findsOneWidget);
    });

    testWidgets('en quechua se ve en quechua', (tester) async {
      await _montar(tester, LanzadorFalso((_) => true), idioma: Idioma.qu);
      expect(find.text(textosQu['centro.buscar']!), findsOneWidget);
      expect(find.text(textosQu['centro.llamar']!), findsWidgets);
    });
  });
}
