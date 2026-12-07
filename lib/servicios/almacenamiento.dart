import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../modelos/registro_historial.dart';

/// Almacenamiento local (SQLite). Todo queda en el teléfono.
class Almacenamiento {
  Almacenamiento._(this._db);

  final Database _db;

  static const int _version = 2;

  static Future<Almacenamiento> abrir() async {
    final ruta = p.join(await getDatabasesPath(), 'epoc_tos.db');
    final db = await openDatabase(
      ruta,
      version: _version,
      onCreate: (db, _) async {
        await db.execute('CREATE TABLE registros('
            'id INTEGER PRIMARY KEY AUTOINCREMENT, fecha_ms INTEGER NOT NULL, '
            'categoria TEXT NOT NULL, duracion_ms INTEGER NOT NULL, '
            'puntuacion REAL, preproceso_ms INTEGER, inferencia_ms INTEGER)');
        await db.execute(
            'CREATE TABLE ajustes(clave TEXT PRIMARY KEY, valor TEXT NOT NULL)');
      },
      onUpgrade: (db, anterior, nueva) async {
        if (anterior < 2) {
          // Idempotente: solo agrega la columna si no existe. Las filas
          // antiguas quedan con NULL.
          await _agregarColumnaSiFalta(db, 'registros', 'puntuacion', 'REAL');
          await _agregarColumnaSiFalta(db, 'registros', 'preproceso_ms', 'INTEGER');
          await _agregarColumnaSiFalta(db, 'registros', 'inferencia_ms', 'INTEGER');
        }
      },
    );
    return Almacenamiento._(db);
  }

  static Future<void> _agregarColumnaSiFalta(
      Database db, String tabla, String columna, String tipo) async {
    final info = await db.rawQuery('PRAGMA table_info($tabla)');
    if (info.any((f) => f['name'] == columna)) return;
    await db.execute('ALTER TABLE $tabla ADD COLUMN $columna $tipo');
  }

  /// Clave del consentimiento vigente. Se cambia cuando cambia el texto del
  /// consentimiento; la clave anterior ('consentimiento') se conserva sin usar.
  static const String claveConsentimiento = 'consentimiento_v2';

  /// Marca de que la persona ya vio la pantalla de bienvenida.
  static const String claveOnboarding = 'onboarding_v1';

  /// Idioma elegido por la persona ('es' o 'qu').
  static const String claveIdioma = 'idioma_v1';

  Future<bool> consentimientoAceptado() async {
    final f = await _db
        .query('ajustes', where: 'clave = ?', whereArgs: [claveConsentimiento]);
    return f.isNotEmpty && f.first['valor'] == '1';
  }

  Future<void> guardarConsentimiento() => _db.insert(
      'ajustes', {'clave': claveConsentimiento, 'valor': '1'},
      conflictAlgorithm: ConflictAlgorithm.replace);

  /// Valor guardado en la tabla `ajustes`, o null si no existe.
  Future<String?> leerAjuste(String clave) async {
    final f = await _db.query('ajustes', where: 'clave = ?', whereArgs: [clave]);
    return f.isEmpty ? null : f.first['valor'] as String;
  }

  Future<void> guardarAjuste(String clave, String valor) => _db.insert(
      'ajustes', {'clave': clave, 'valor': valor},
      conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> guardarRegistro(RegistroHistorial r) =>
      _db.insert('registros', r.aMapa());

  Future<List<RegistroHistorial>> listarRegistros() async {
    final f = await _db.query('registros', orderBy: 'fecha_ms DESC');
    return f.map(RegistroHistorial.deMapa).toList();
  }

  Future<void> borrarHistorial() => _db.delete('registros');
}
