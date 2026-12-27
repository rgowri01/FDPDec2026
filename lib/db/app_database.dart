import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import '../models/faculty.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  sqflite.Database? _db;

  Future<sqflite.Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await sqflite.getDatabasesPath();
    final path = join(dbPath, 'fdp_app.db');

    _db = await sqflite.openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE faculty (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            dept TEXT NOT NULL,
            email TEXT NOT NULL,
            photo_path TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE fdp_schedule (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            venue TEXT NOT NULL,
            date_range TEXT NOT NULL,
            speaker TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  Future<int> insertFaculty(Faculty faculty) async {
    final db = await database;
    return db.insert('faculty', faculty.toMap()..remove('id'));
  }

  Future<List<Faculty>> getAllFaculty() async {
    final db = await database;
    final rows = await db.query('faculty', orderBy: 'name ASC');
    return rows.map(Faculty.fromMap).toList();
  }

  Future<int> updateFaculty(Faculty faculty) async {
    final db = await database;
    return db.update(
      'faculty',
      faculty.toMap(),
      where: 'id = ?',
      whereArgs: [faculty.id],
    );
  }

  Future<int> deleteFaculty(int id) async {
    final db = await database;
    return db.delete('faculty', where: 'id = ?', whereArgs: [id]);
  }
}
