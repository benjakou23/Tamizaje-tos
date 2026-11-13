import 'dart:typed_data';

import 'package:epoc_tos/modelos/resultado_tos.dart';
import 'package:epoc_tos/servicios/clasificador.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el simulado es estable para el mismo audio y respeta el umbral', () async {
    final audio = Float32List.fromList(List.generate(48000, (i) => (i % 100) / 100 - 0.5));
    final c = ClasificadorSimulado(umbral: 0.5);
    final a = await c.clasificar(audio);
    final b = await c.clasificar(audio);
    expect(a.puntuacion, b.puntuacion);
    expect(a.categoria, a.puntuacion >= 0.5 ? CategoriaResultado.posibleAnomalia : CategoriaResultado.sinPatronDeAlerta);
  });
}
