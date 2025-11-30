import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const _dbName = 'health_mate.db';
  static const _dbVersion = 2;

  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
     
        try {
          await db.execute('DROP TABLE IF EXISTS users');
        } catch (e) {
          // Ignore error
        }
        try {
          await db.execute('DROP TABLE IF EXISTS health_records');
        } catch (e) {
          // Ignore error
        }
        // Recreate tables
        await _onCreate(db, newVersion);
      },
    );
  }

  FutureOr<void> _onCreate(Database db, int version) async {
    // health_records table
    await db.execute('''
      CREATE TABLE health_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        steps INTEGER NOT NULL,
        calories INTEGER NOT NULL,
        water INTEGER NOT NULL
      )
    ''');

    // users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // Insert dummy records for testing
    await db.insert('health_records', {
      'date': '2025-01-01',
      'steps': 5000,
      'calories': 300,
      'water': 1500,
    });
    await db.insert('health_records', {
      'date': '2025-01-02',
      'steps': 8000,
      'calories': 450,
      'water': 2000,
    });
  }
}
