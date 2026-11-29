// Comprobaciones para publicar el repositorio. Se ejecutan desde la raíz.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Únicos audios permitidos en el repo; todos de COUGHVID (CC BY 4.0) según
/// README.md y "Acerca de". Si se añade otro, hay que registrar su origen aquí.
const _audiosPermitidos = {
  'assets/modelo/golden/golden_00.wav',
  'assets/modelo/golden/golden_01.wav',
  'assets/modelo/golden/golden_02.wav',
  'assets/modelo/golden/golden_03.wav',
  'assets/modelo/golden/golden_04.wav',
  'assets/modelo/golden/golden_05.wav',
  'assets/modelo/autoprueba/largo_00.wav',
  'assets/modelo/autoprueba/largo_01.wav',
  'assets/modelo/autoprueba/largo_02.wav',
  'test/fixtures/golden_v2/largo_00.wav',
  'test/fixtures/golden_v2/largo_01.wav',
  'test/fixtures/golden_v2/largo_02.wav',
};

const _extensionesAudio = {'.wav', '.mp3', '.ogg', '.flac', '.m4a', '.aac', '.opus'};

void main() {
  test('solo hay audios de la lista permitida (ninguno de Coswara)', () {
    final encontrados = <String>{};
    for (final dir in ['assets', 'test', 'lib', 'tool', 'docs']) {
      for (final f in Directory(dir).listSync(recursive: true).whereType<File>()) {
        final ruta = f.path.replaceAll('\\', '/');
        if (_extensionesAudio.any(ruta.toLowerCase().endsWith)) encontrados.add(ruta);
      }
    }
    expect(encontrados, _audiosPermitidos);
    expect(encontrados.where((r) => r.toLowerCase().contains('coswara')), isEmpty);
  });

  test('existe LICENSE (MIT)', () {
    final t = File('LICENSE').readAsStringSync();
    expect(t, startsWith('MIT License'));
  });

  test('el README declara que no diagnostica y las atribuciones', () {
    final t = File('README.md').readAsStringSync();
    expect(t, contains('no es una herramienta diagnóstica'));
    expect(t, contains('COUGHVID'));
    expect(t, contains('CC BY 4.0'));
    expect(t, contains('no incluye ningún audio'));
    expect(t, contains('Coswara'));
    expect(t, contains('flutter test'));
    expect(t, contains('flutter build apk --release'));
    expect(t, contains('7 veces'));
  });

  test('.gitignore no ignora el modelo ni los fixtures, y sí los APK y las claves', () {
    final lineas = File('.gitignore')
        .readAsLinesSync()
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty && !l.startsWith('#'))
        .toList();
    for (final prohibido in ['assets', 'assets/', 'assets/modelo', 'assets/modelo/', 'test', 'test/', 'test/fixtures']) {
      expect(lineas, isNot(contains(prohibido)));
      expect(lineas, isNot(contains('/$prohibido')));
    }
    expect(lineas, containsAll(['*.apk', '*.jks', '*.keystore', 'key.properties']));
  });

  test('ningún archivo del repo con datos personales obvios (rutas locales)', () {
    for (final dir in ['lib', 'test', 'tool', 'assets/config']) {
      for (final f in Directory(dir).listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.dart') && !f.path.endsWith('.json')) continue;
        if (f.path.replaceAll('\\', '/').endsWith('test/repositorio_test.dart')) continue;
        final t = f.readAsStringSync();
        expect(t, isNot(contains(r'C:\Users')), reason: f.path);
        expect(t, isNot(contains('/Users/')), reason: f.path);
      }
    }
  });
}
