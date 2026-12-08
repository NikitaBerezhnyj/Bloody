import 'dart:io';

import 'package:bloody/services/database_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Runs the app's real schema on a throwaway SQLite file. Each test starts
/// with empty tables; the folder is deleted when the test file finishes.
void useFakeDatabase() {
  late Directory dir;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    dir = await Directory.systemTemp.createTemp('bloody_test_db_');
    await databaseFactory.setDatabasesPath(dir.path);
  });

  setUp(() async {
    final db = await DatabaseService.getDatabase();
    await db.delete('users');
    await db.delete('donations');
  });

  tearDownAll(() async {
    await (await DatabaseService.getDatabase()).close();
    await dir.delete(recursive: true);
  });
}
