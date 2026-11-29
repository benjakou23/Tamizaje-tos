import 'dart:io';

import 'package:epoc_tos/pantallas/textos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('los datos de contacto no son marcadores pendientes', () {
    for (final t in [tesistaNombre, tesistaInstitucion, tesistaCorreo]) {
      expect(t.trim(), isNotEmpty);
      expect(t, isNot(contains('COMPLETAR')));
    }
  });

  test('contacto: dos correos institucionales', () {
    expect(RegExp(r'[\w.]+@uss\.edu\.pe').allMatches(tesistaCorreo).length, 2);
  });

  test('ningún marcador [COMPLETAR…] queda en lib/', () {
    final restos = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && f.readAsStringSync().contains('[COMPLETAR'))
          f.path
    ];
    expect(restos, isEmpty);
  });

  test('versionApp coincide con el nombre de versión de pubspec.yaml', () {
    final m = RegExp(r'^version:\s*(\d+\.\d+\.\d+)\+(\d+)', multiLine: true)
        .firstMatch(File('pubspec.yaml').readAsStringSync());
    expect(m, isNotNull);
    expect(versionApp, m!.group(1));
  });
}
