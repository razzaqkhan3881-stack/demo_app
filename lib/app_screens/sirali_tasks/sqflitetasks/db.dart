import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class Db {
  Database? _database;
  Db();
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDB();
    return _database!;
  }

  Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'notepad.db');
    return await openDatabase(  
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notepad(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            description TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertNote(Map<String, dynamic> note) async {
    final db = await database;
    return await db.insert('notepad', note);
  }
 Future<List<Map<String, dynamic>>> getNotes() async {
    final db = await database;
    return await db.query('notepad');
  }

  Future<int> updateNote(Map<String, dynamic> note) async {
    final db = await database;
    return await db.update(
      'notepad',
      note,
      where: 'id = ?',
      whereArgs: [note['id']],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete(
      'notepad',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
}