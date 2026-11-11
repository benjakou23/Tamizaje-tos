import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../modelos/registro_historial.dart';

/// Almacenamiento local (SQLite). Todo queda en el teléfono.
class Almacenamiento {
  Almacenamiento._(this._db);

  final Database _db;

  static Future<Almacenamiento> abrir() async {
    final ruta = p.join(await getDatabasesPath(), 'epoc_tos.db');
    final db = await openDatabase(ruta, version: 1, onCreate: (db, _) async {
      await db.execute('CREATE TABLE registros('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, fecha_ms INTEGER NOT NULL, '
          'categoria TEXT NOT NULL, duracion_ms INTEGER NOT NULL)');
      await db.execute(
          'CREATE TABLE ajustes(clave TEXT PRIMARY KEY, valor TEXT NOT NULL)');
    });
    return Almacenamiento._(db);
  }

  Future<bool> consentimientoAceptado() async {
    final f = await _db
        .query('ajustes', where: 'clave = ?', whereArgs: ['consentimiento']);
    return f.isNotEmpty && f.first['valor'] == '1';
  }

  Future<void> guardarConsentimiento() => _db.insert(
      'ajustes', {'clave': 'consentimiento', 'valor': '1'},
      conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> guardarRegistro(RegistroHistorial r) =>
      _db.insert('registros', r.aMapa());

  Future<List<RegistroHistorial>> listarRegistros() async {
    final f = await _db.query('registros', orderBy: 'fecha_ms DESC');
    return f.map(RegistroHistorial.deMapa).toList();
  }

  Future<void> borrarHistorial() => _db.delete('registros');
}
