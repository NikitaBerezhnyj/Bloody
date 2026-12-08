import 'package:bloody/core/providers/database_provider.dart';
import 'package:bloody/features/backup/data/backup_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(databaseProvider)),
);
