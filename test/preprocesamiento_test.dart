// Pruebas del preprocesamiento contra los log-Mel calculados en Python.
// Leen con File (sin rootBundle). Ejecutar desde la raíz del proyecto.
import 'package:flutter_test/flutter_test.dart';

import '../tool/utilidades_preproceso.dart';

void main() {
  final fb = cargarBanco();
  final win = cargarHann();
  final esp = leerEsperadosV2();

  group('(a) golden: ventana int16/32767 -> logMelDeVentana', () {
    for (final e in (esp['goldens'] as List).cast<Map<String, dynamic>>()) {
      test(e['archivo'] as String, () {
        final d = comparaA(e['archivo'] as String, e['bin'] as String, fb, win);
        expect(d.media, lessThanOrEqualTo(1e-3), reason: 'media=${d.media}');
        expect(d.maxima, lessThanOrEqualTo(5e-3), reason: 'máxima=${d.maxima}');
      });
    }
  });

  group('(c) largos sin normalizar: camino completo', () {
    for (final e in (esp['largos'] as List).cast<Map<String, dynamic>>()) {
      test(e['archivo'] as String, () {
        final d = comparaC(e['archivo'] as String, e['bin'] as String, fb, win);
        expect(d.media, lessThanOrEqualTo(2e-3), reason: 'media=${d.media}');
        expect(d.maxima, lessThanOrEqualTo(0.05), reason: 'máxima=${d.maxima}');
        expect((d.inicio - (e['inicio_muestra'] as int)).abs(), lessThanOrEqualTo(160),
            reason: 'inicio Dart=${d.inicio}');
      });
    }
  });
}
