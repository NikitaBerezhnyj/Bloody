import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<Database> openAppDatabase() async {
  final dbPath = await getDatabasesPath();
  final path = join(dbPath, 'bloody.db');

  return openDatabase(
    path,
    version: 4,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          birthday TEXT,
          gender TEXT,
          bloodType TEXT,
          createdAt TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE donations(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date TEXT,
          time TEXT,
          type TEXT,
          feeling TEXT,
          notes TEXT
        )
      ''');
    },
    onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await db.execute('ALTER TABLE users ADD COLUMN createdAt TEXT');
      }
      if (oldVersion < 3) {
        await db.execute(
          'ALTER TABLE donations ADD COLUMN time TEXT DEFAULT "12:00"',
        );
      }
      if (oldVersion < 4) {
        await db.execute('ALTER TABLE users ADD COLUMN birthday TEXT');
      }
    },
  );
}

Future<void> clearAppData(Database db) async {
  await db.delete('users');
  await db.delete('donations');
}
