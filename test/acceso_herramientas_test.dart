import 'package:epoc_tos/pantallas/acerca_de.dart';
import 'package:epoc_tos/pantallas/textos.dart';
import 'package:epoc_tos/servicios/acceso_herramientas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ContadorToques (lógica pura)', () {
    final t0 = DateTime(2026, 1, 1, 12);

    test('se activa exactamente al 7.º toque seguido', () {
      final c = ContadorToques();
      for (var i = 0; i < toquesNecesarios - 1; i++) {
        expect(c.registrar(t0.add(Duration(milliseconds: 200 * i))), isFalse);
      }
      expect(c.registrar(t0.add(const Duration(seconds: 2))), isTrue);
    });

    test('una pausa larga reinicia la cuenta', () {
      final c = ContadorToques();
      for (var i = 0; i < 5; i++) {
        c.registrar(t0.add(Duration(milliseconds: 100 * i)));
      }
      expect(c.registrar(t0.add(const Duration(seconds: 10))), isFalse);
      expect(c.cuenta, 1);
    });

    test('tras activarse, la cuenta vuelve a cero', () {
      final c = ContadorToques();
      for (var i = 0; i < toquesNecesarios; i++) {
        c.registrar(t0.add(Duration(milliseconds: 100 * i)));
      }
      expect(c.cuenta, 0);
    });
  });

  group('AcercaDe (widget)', () {
    Future<void> tocar(WidgetTester tester, int veces) async {
      for (var i = 0; i < veces; i++) {
        await tester.tap(find.text('Versión $versionApp'));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('muestra la versión', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AcercaDe()));
      expect(find.text('Versión $versionApp'), findsOneWidget);
    });

    testWidgets('7 toques abren las herramientas', (tester) async {
      var abiertas = 0;
      await tester.pumpWidget(MaterialApp(home: AcercaDe(alAbrirHerramientas: () => abiertas++)));
      await tester.scrollUntilVisible(find.text('Versión $versionApp'), 200,
          scrollable: find.byType(Scrollable).first);
      await tocar(tester, 7);
      expect(abiertas, 1);
    });

    testWidgets('6 toques no las abren', (tester) async {
      var abiertas = 0;
      await tester.pumpWidget(MaterialApp(home: AcercaDe(alAbrirHerramientas: () => abiertas++)));
      await tester.scrollUntilVisible(find.text('Versión $versionApp'), 200,
          scrollable: find.byType(Scrollable).first);
      await tocar(tester, 6);
      expect(abiertas, 0);
    });

    testWidgets('sin callback, 7 toques no hacen nada (no falla)', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AcercaDe()));
      await tester.scrollUntilVisible(find.text('Versión $versionApp'), 200,
          scrollable: find.byType(Scrollable).first);
      await tocar(tester, 7);
      expect(tester.takeException(), isNull);
    });
  });
}
