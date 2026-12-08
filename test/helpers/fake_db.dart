import 'package:bloody/features/donations/data/donation_repository.dart';
import 'package:bloody/features/profile/data/user_repository.dart';
import 'dart:io';

import 'package:bloody/core/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

DonationRepository donationRepository() =>
    DonationRepository(openAppDatabase());

UserRepository userRepository() => UserRepository(openAppDatabase());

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
    await clearAppData(await openAppDatabase());
  });

  tearDownAll(() async {
    await (await openAppDatabase()).close();
    await dir.delete(recursive: true);
  });
}
