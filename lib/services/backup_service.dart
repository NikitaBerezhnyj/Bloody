import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:bloody/core/db/database_service.dart';

class BackupService {
  static Future<void> exportBackup(BuildContext context) async {
    final payload = await buildBackup();

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/bloody_backup.json');
    await file.writeAsString(payload);

    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], subject: 'Bloody — backup'),
    );
  }

  /// Returns null when the user cancels the file picker.
  static Future<bool?> importBackup() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (picked == null) return null;

    try {
      return await restoreBackup(utf8.decode(await picked.readAsBytes()));
    } catch (_) {
      return false;
    }
  }

  static Future<String> buildBackup() async {
    final db = await DatabaseService.getDatabase();

    return jsonEncode({
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'users': await db.query('users'),
      'donations': await db.query('donations'),
    });
  }

  /// Replaces the profile and the donations with the backup's. Returns false
  /// and changes nothing when [content] is not a backup.
  static Future<bool> restoreBackup(String content) async {
    try {
      final Map<String, dynamic> data = jsonDecode(content);

      if (!data.containsKey('users') || !data.containsKey('donations')) {
        return false;
      }

      final db = await DatabaseService.getDatabase();

      await db.transaction((txn) async {
        await txn.delete('users');
        await txn.delete('donations');

        for (final u in (data['users'] as List)) {
          await txn.insert('users', Map<String, dynamic>.from(u));
        }
        for (final d in (data['donations'] as List)) {
          await txn.insert('donations', Map<String, dynamic>.from(d));
        }
      });

      return true;
    } catch (_) {
      return false;
    }
  }
}
