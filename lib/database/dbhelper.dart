import 'package:demo_app/model/bmi.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;
  static Future<Database>? _dbOpening;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final opening = _dbOpening ??= initDB();
    try {
      return _db = await opening;
    } on Object {
      if (identical(_dbOpening, opening)) _dbOpening = null;
      rethrow;
    }
  }

  Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'payslip.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE bmiusers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, height REAL, weight REAL)',
        );
      },
    );
  }

  // CREATE
  Future<int> insertBMI(Bmi bmi) async {
    final dbClient = await db;
    return await dbClient.insert('bmiusers', bmi.toMap());
  }

  // READ - All
  Future<List<Bmi>> getAllBMI() async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'bmiusers',
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (i) => Bmi.fromMap(maps[i]));
  }

  // READ - One
  Future<Bmi?> getBMI(int id) async {
    final dbClient = await db;
    final maps = await dbClient.query(
      'bmiusers',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) return Bmi.fromMap(maps.first);
    return null;
  }

  // UPDATE
  Future<int> updateBMI(Bmi bmi) async {
    final dbClient = await db;
    return await dbClient.update(
      'bmiusers',
      bmi.toMap(),
      where: 'id = ?',
      whereArgs: [bmi.id],
    );
  }

  // DELETE
  Future<int> deleteBMI(int id) async {
    final dbClient = await db;
    return await dbClient.delete('bmiusers', where: 'id = ?', whereArgs: [id]);
  }
}
