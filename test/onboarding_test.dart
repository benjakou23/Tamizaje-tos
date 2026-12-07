import 'dart:io';

import 'package:epoc_tos/idioma/idioma.dart';
import 'package:epoc_tos/pantallas/onboarding.dart';
import 'package:epoc_tos/tema/tema_salud.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> montar(WidgetTester tester, VoidCallback alTerminar) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: construirTema(), home: Onboarding(alTerminar: alTerminar)));
    await tester.pump();
  }

  test('hay 3 páginas y los textos (en español) respetan las reglas de redacción', () {
    expect(paginasBienvenida, 3);
    const es = Textos(Idioma.es);
    for (var n = 1; n <= paginasBienvenida; n++) {
      final t = '${es.t('onb.$n.a')}${es.t('onb.$n.b')} ${es.t('onb.$n.c')}'.toLowerCase();
      for (final prohibida in ['epoc', 'riesgo', 'sano', 'confiable', 'detecta enfermedad']) {
        expect(t, isNot(contains(prohibida)), reason: 'página $n');
      }
    }
    // Aclara que no diagnostica y que puede equivocarse (última página).
    expect(es.t('onb.3.c'), contains('No diagnostica'));
    expect(es.t('onb.3.c'), contains('equivocarse'));
  });

  test('los recursos gráficos existen', () {
    for (final r in ['assets/imagenes/logo.png', 'assets/imagenes/onboarding_1.png']) {
      expect(File(r).existsSync(), isTrue, reason: r);
    }
  });

  testWidgets('primera página: marca, título y botón "Siguiente"', (tester) async {
    await montar(tester, () {});
    expect(find.text('Siguiente'), findsOneWidget);
    expect(find.text('Omitir'), findsOneWidget);
    expect(find.textContaining('Un modelo de inteligencia artificial'), findsOneWidget);
    expect(find.textContaining('Alerta orientativa a partir del sonido de la tos'), findsOneWidget);
  });

  testWidgets('recorre las 3 páginas y "Comenzar" termina', (tester) async {
    var terminado = 0;
    await montar(tester, () => terminado++);

    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Se procesa sin internet'), findsOneWidget);
    expect(find.text('Siguiente'), findsOneWidget);
    expect(terminado, 0);

    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No diagnostica ni reemplaza'), findsOneWidget);
    expect(find.text('Comenzar'), findsOneWidget);
    expect(find.text('Siguiente'), findsNothing);
    expect(terminado, 0);

    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
    expect(terminado, 1);
  });

  testWidgets('"Omitir" termina en cualquier página', (tester) async {
    var terminado = 0;
    await montar(tester, () => terminado++);
    await tester.tap(find.text('Omitir'));
    expect(terminado, 1);
  });

  testWidgets('deslizar cambia de página', (tester) async {
    await montar(tester, () {});
    await tester.fling(find.byType(PageView), const Offset(-250, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.textContaining('Se procesa sin internet'), findsOneWidget);
  });

  group('alturaIlustracion (tamaño según el alto disponible)', () {
    test('pantalla alta: tope de cada página', () {
      expect(alturaIlustracion(800, 0), 300);
      expect(alturaIlustracion(800, 1), 260);
      expect(alturaIlustracion(800, 2), 260);
    });

    test('pantalla baja: la ilustración se reduce', () {
      expect(alturaIlustracion(450, 0), lessThan(alturaIlustracion(800, 0)));
      expect(alturaIlustracion(450, 1), lessThan(alturaIlustracion(800, 1)));
    });

    test('nunca baja de 110 dp ni sube del tope, y no decrece al crecer la pantalla', () {
      for (final i in [0, 1, 2]) {
        double anterior = 0;
        for (var h = 200.0; h <= 1200; h += 10) {
          final a = alturaIlustracion(h, i);
          expect(a, inInclusiveRange(110, i == 0 ? 300 : 260));
          expect(a, greaterThanOrEqualTo(anterior));
          anterior = a;
        }
      }
    });
  });
}
