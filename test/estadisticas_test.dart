import 'package:epoc_tos/servicios/benchmark_csv.dart';
import 'package:epoc_tos/servicios/estadisticas.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mediana', () {
    test('1 elemento', () => expect(mediana([7]), 7));
    test('2 elementos: promedio', () => expect(mediana([10, 2]), 6));
    test('impar desordenado', () => expect(mediana([9, 1, 5, 3, 7]), 5));
    test('par desordenado', () => expect(mediana([4, 1, 3, 2]), 2.5));
    test('100 elementos desordenados', () {
      final v = List<double>.generate(100, (i) => (i * 37 % 100) + 1.0); // permutación de 1..100
      expect(mediana(v), 50.5);
    });
    test('no modifica la lista de entrada', () {
      final v = [3.0, 1.0, 2.0];
      mediana(v);
      expect(v, [3.0, 1.0, 2.0]);
    });
    test('lista vacía lanza', () => expect(() => mediana([]), throwsArgumentError));
  });

  group('percentil 95 (interpolación lineal)', () {
    test('1 elemento', () => expect(percentil95([4]), 4));
    test('2 elementos', () => expect(percentil95([10, 0]), closeTo(9.5, 1e-12)));
    test('100 elementos desordenados', () {
      final v = List<double>.generate(100, (i) => (i * 37 % 100) + 1.0);
      // posición 0.95*99 = 94.05 -> 95 + 0.05*(96-95)
      expect(percentil95(v), closeTo(95.05, 1e-9));
    });
    test('percentil 0 y 100 son mínimo y máximo', () {
      final v = [5.0, 1.0, 9.0, 3.0];
      expect(percentil(v, 0), 1);
      expect(percentil(v, 100), 9);
    });
    test('p fuera de rango lanza', () => expect(() => percentil([1], 101), throwsArgumentError));
  });

  group('resumir', () {
    test('mín, mediana, p95 y máx de datos desordenados', () {
      final r = resumir([30, 10, 20, 50, 40]);
      expect(r.minimo, 10);
      expect(r.mediana, 30);
      expect(r.p95, closeTo(48, 1e-9)); // 40 + 0.8*(50-40)... posición 3.8
      expect(r.maximo, 50);
    });
    test('un solo dato', () {
      final r = resumir([2.5]);
      expect([r.minimo, r.mediana, r.p95, r.maximo], [2.5, 2.5, 2.5, 2.5]);
    });
  });

  test('cambioPorcentual', () {
    expect(cambioPorcentual(100, 110), closeTo(10, 1e-12));
    expect(cambioPorcentual(50, 25), closeTo(-50, 1e-12));
    expect(() => cambioPorcentual(0, 1), throwsArgumentError);
  });

  group('CSV del benchmark', () {
    test('campoCsv escapa comas, comillas y saltos de línea', () {
      expect(campoCsv('abc'), 'abc');
      expect(campoCsv('a,b'), '"a,b"');
      expect(campoCsv('di "x"'), '"di ""x"""');
      expect(campoCsv('a\nb'), '"a\nb"');
    });

    test('una fila por métrica con cabecera', () {
      final csv = generarCsvBenchmark(DatosBenchmark(
        dispositivo: 'Equipo, A',
        android: '16',
        ramGb: '8',
        observaciones: '',
        fecha: DateTime.utc(2026, 11, 12, 20),
        metricas: {
          'total': resumir([1, 2, 3]),
          'inferencia': resumir([4]),
        },
        primeras10Ms: 2,
        ultimas10Ms: 2.2,
        cambioPct: 10,
        rssAntesMb: 100,
        rssDespuesMb: 101.5,
      ));
      final l = csv.trimRight().split('\n');
      expect(l.length, 3);
      expect(l[0], cabeceraBenchmark);
      expect(l[1], startsWith('"Equipo, A",16,8,,2026-11-12T20:00:00.000Z,total,1.000,2.000,'));
      expect(l[2], contains(',inferencia,4.000,4.000,4.000,4.000,'));
      expect(l[1], endsWith(',2.000,2.200,10.00,100.0,101.5'));
    });
  });
}
