// ignore_for_file: avoid_print
// Verificación informativa: dart run tool/verificar_preproceso.dart
import 'utilidades_preproceso.dart';

String f(double v) => v.toStringAsExponential(2);

void main() {
  final fb = cargarBanco();
  final win = cargarHann();
  final esp = leerEsperadosV2();

  print('(a) golden: ventana int16/32767 -> logMelDeVentana vs Python');
  print('(b) golden: camino completo (int16/32768) vs Python  [informativo]');
  for (final e in (esp['goldens'] as List).cast<Map<String, dynamic>>()) {
    final w = e['archivo'] as String, bin = e['bin'] as String;
    final a = comparaA(w, bin, fb, win);
    final b = comparaB(w, bin, fb, win);
    print('$w  (a) media=${f(a.media)} max=${f(a.maxima)}'
        '  | (b) media=${f(b.media)} max=${f(b.maxima)}'
        '  cambian=${b.cambian}/${b.noNulas} no nulas '
        '(${(100 * b.cambian / b.noNulas).toStringAsFixed(2)} %), '
        'de ellas con |valor| = original-1: ${b.menosUno}');
  }
  print('(c) largos: camino completo vs Python');
  for (final e in (esp['largos'] as List).cast<Map<String, dynamic>>()) {
    final w = e['archivo'] as String, bin = e['bin'] as String;
    final c = comparaC(w, bin, fb, win);
    print('$w  media=${f(c.media)} max=${f(c.maxima)}'
        '  inicio Dart=${c.inicio} esperado=${e['inicio_muestra']}');
  }
}
