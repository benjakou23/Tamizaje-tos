import 'dart:io';

import 'package:epoc_tos/pantallas/benchmark.dart';
import 'package:epoc_tos/pantallas/textos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app(Widget hijo) => MaterialApp(home: Scaffold(body: hijo));

  testWidgets('compilación no release: el aviso se ve y es de color de error', (tester) async {
    await tester.pumpWidget(app(const AvisoNoRelease(esRelease: false)));
    expect(find.text(textoAvisoNoRelease), findsOneWidget);
    final texto = tester.widget<Text>(find.text(textoAvisoNoRelease));
    final tema = Theme.of(tester.element(find.byType(AvisoNoRelease)));
    expect(texto.style?.color, tema.colorScheme.error);
    expect(texto.style?.fontWeight, FontWeight.bold);
  });

  testWidgets('compilación release: no se muestra nada', (tester) async {
    await tester.pumpWidget(app(const AvisoNoRelease(esRelease: true)));
    expect(find.text(textoAvisoNoRelease), findsNothing);
  });

  testWidgets('por defecto sigue a kReleaseMode (flutter test no es release: se ve)', (tester) async {
    await tester.pumpWidget(app(const AvisoNoRelease()));
    expect(find.text(textoAvisoNoRelease), findsOneWidget);
  });

  test('la versión de la app es 1.1.0+3 en pubspec y en Acerca de', () {
    final m = RegExp(r'^version:\s*(\S+)', multiLine: true)
        .firstMatch(File('pubspec.yaml').readAsStringSync());
    expect(m!.group(1), '1.1.0+3');
    expect(versionApp, '1.1.0');
  });
}
