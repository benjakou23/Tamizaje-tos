import 'package:epoc_tos/modelos/registro_historial.dart';
import 'package:epoc_tos/modelos/resultado_tos.dart';
import 'package:epoc_tos/servicios/exportar_csv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fecha = DateTime.utc(2026, 11, 12, 15, 30, 0);

  group('lectura tolerante del registro', () {
    test('registro antiguo (simulado: alto/bajo, columnas nuevas NULL)', () {
      for (final valor in ['alto', 'bajo']) {
        final r = RegistroHistorial.deMapa({
          'id': 1,
          'fecha_ms': fecha.millisecondsSinceEpoch,
          'categoria': valor,
          'duracion_ms': 5000,
          'puntuacion': null,
          'preproceso_ms': null,
          'inferencia_ms': null,
        });
        expect(r.esAntiguo, isTrue);
        expect(r.categoria, isNull);
        expect(r.puntuacion, isNull);
      }
    });

    test('fila sin las claves nuevas tampoco falla', () {
      final r = RegistroHistorial.deMapa(
          {'id': 2, 'fecha_ms': 0, 'categoria': 'alto', 'duracion_ms': 3000});
      expect(r.esAntiguo, isTrue);
    });

    test('registro nuevo', () {
      final r = RegistroHistorial.deMapa({
        'id': 3,
        'fecha_ms': fecha.millisecondsSinceEpoch,
        'categoria': 'posibleAnomalia',
        'duracion_ms': 5250,
        'puntuacion': 0.7,
        'preproceso_ms': 120,
        'inferencia_ms': 8,
      });
      expect(r.esAntiguo, isFalse);
      expect(r.categoria, CategoriaResultado.posibleAnomalia);
      expect(r.alerta, isTrue);
      expect(r.puntuacion, 0.7);
      expect(r.preprocesoMs, 120);
      expect(r.inferenciaMs, 8);
    });

    test('ida y vuelta aMapa/deMapa de un resultado', () {
      const res = ResultadoTos(
          puntuacion: 0.5, alerta: false, umbral: 0.6199, preprocesoMs: 90, inferenciaMs: 4);
      final r = RegistroHistorial.deResultado(res,
          fecha: fecha, duracion: const Duration(seconds: 4));
      final de = RegistroHistorial.deMapa(r.aMapa());
      expect(de.categoria, CategoriaResultado.sinPatronDeAlerta);
      expect(de.alerta, isFalse);
      expect(de.puntuacion, 0.5);
      expect(de.preprocesoMs, 90);
      expect(de.inferenciaMs, 4);
      expect(de.duracion, const Duration(seconds: 4));
    });
  });

  group('CSV', () {
    final nuevoAlerta = RegistroHistorial(
        fecha: fecha,
        categoria: CategoriaResultado.posibleAnomalia,
        duracion: const Duration(milliseconds: 5250),
        puntuacion: 0.75,
        preprocesoMs: 120,
        inferenciaMs: 8);
    final nuevoSin = RegistroHistorial(
        fecha: fecha.add(const Duration(minutes: 1)),
        categoria: CategoriaResultado.sinPatronDeAlerta,
        duracion: const Duration(seconds: 3),
        puntuacion: 0.25,
        preprocesoMs: 100,
        inferenciaMs: 5);
    final antiguo = RegistroHistorial(
        fecha: fecha, categoria: null, duracion: const Duration(seconds: 4));

    test('cabecera, filas y exclusión de antiguos', () {
      final lineas = generarCsv([nuevoAlerta, antiguo, nuevoSin]).trimRight().split('\n');
      expect(lineas, [
        'fecha_iso,puntuacion,alerta,duracion_s,preproceso_ms,inferencia_ms',
        '2026-11-12T15:30:00.000Z,0.75,1,5.25,120,8',
        '2026-11-12T15:31:00.000Z,0.25,0,3.00,100,5',
      ]);
    });

    test('solo antiguos: solo la cabecera', () {
      expect(generarCsv([antiguo]).trimRight(), cabeceraCsv);
    });
  });
}
