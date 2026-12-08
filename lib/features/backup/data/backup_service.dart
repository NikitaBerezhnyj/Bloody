import 'package:kolo_backup/kolo_backup.dart';
import 'package:sqflite/sqflite.dart';

const bloodyBackup = KoloBackup(format: 'bloody-backup', version: 1);

class BackupService {
  BackupService(this._database);

  final Future<Database> _database;

  Future<void> exportBackup() async => bloodyBackup.share(await buildBackup());

  /// Returns null when the user cancels the file picker.
  Future<bool?> importBackup() async {
    try {
      final data = await bloodyBackup.pick();
      return data == null ? null : await restoreBackup(data);
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, Object?>> buildBackup() async {
    final db = await _database;

    return {
      'users': await db.query('users'),
      'donations': await db.query('donations'),
    };
  }

  /// Replaces the profile and the donations with the backup's. Returns false
  /// and changes nothing when [data] is not laid out like [buildBackup].
  Future<bool> restoreBackup(Map<String, dynamic> data) async {
    try {
      final users = data['users'] as List;
      final donations = data['donations'] as List;
      final db = await _database;

      await db.transaction((txn) async {
        await txn.delete('users');
        await txn.delete('donations');

        for (final u in users) {
          await txn.insert('users', Map<String, dynamic>.from(u));
        }
        for (final d in donations) {
          await txn.insert('donations', Map<String, dynamic>.from(d));
        }
      });

      return true;
    } catch (_) {
      return false;
    }
  }
}
