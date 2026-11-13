// Falla si en lib/ o assets/config/ aparece redacción que la app no debe usar.
// Lee con File; ejecutar desde la raíz del proyecto.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Palabras prohibidas. EPOC, ONNX y OPERA distinguen mayúsculas (así no chocan
/// con el nombre del paquete `epoc_tos` ni con la clase `EpocTosApp`).
final _prohibidas = <String, RegExp>{
  'EPOC': RegExp(r'\bEPOC\b'),
  'ONNX': RegExp(r'ONNX'),
  'OPERA': RegExp(r'OPERA'),
  'riesgo': RegExp(r'riesgo', caseSensitive: false),
  'sano': RegExp(r'\bsan[oa]s?\b', caseSensitive: false),
};

/// Excepciones explícitas: archivo -> palabras permitidas y por qué.
/// Ahora mismo no hay ninguna. Si el código que lee valores antiguos de la base
/// tuviera que nombrarlos, se añade aquí con su justificación.
const Map<String, Set<String>> _excepciones = {};

void main() {
  test('lib/ y assets/config/ no contienen redacción prohibida', () {
    final archivos = <File>[
      ...Directory('lib').listSync(recursive: true).whereType<File>(),
      ...Directory('assets/config').listSync(recursive: true).whereType<File>(),
    ].where((f) => f.path.endsWith('.dart') || f.path.endsWith('.json'));

    final fallos = <String>[];
    for (final f in archivos) {
      final ruta = f.path.replaceAll('\\', '/');
      final permitidas = _excepciones[ruta] ?? const <String>{};
      final lineas = f.readAsLinesSync();
      for (var i = 0; i < lineas.length; i++) {
        _prohibidas.forEach((nombre, re) {
          if (!permitidas.contains(nombre) && re.hasMatch(lineas[i])) {
            fallos.add('$ruta:${i + 1} contiene "$nombre": ${lineas[i].trim()}');
          }
        });
      }
    }
    expect(fallos, isEmpty, reason: fallos.join('\n'));
  });

  test('las dos categorías y el mensaje fijo existen con el texto exacto', () {
    final texto = File('lib/modelos/resultado_tos.dart').readAsStringSync();
    expect(texto, contains("'Posible anomalía respiratoria'"));
    expect(texto, contains("'Sin patrón de alerta'"));
    expect(texto, contains('Resultado orientativo. No reemplaza una evaluación médica.'));
  });
}
