import 'package:bloody/features/backup/providers/backup_service_provider.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

/// Replaces the profile and donations with a backup file's. [confirm] is
/// false where nothing is there to be replaced.
Future<void> importBackup(
  BuildContext context,
  WidgetRef ref, {
  bool confirm = true,
}) async {
  final t = AppLocalizations.of(context)!;
  if (confirm) {
    final confirmed = await showKoloConfirm(
      context,
      title: t.importConfirmTitle,
      message: t.importConfirmContent,
      confirmLabel: t.importBackup,
    );
    if (!confirmed) return;
  }

  final success = await ref.read(backupServiceProvider).importBackup();
  if (!context.mounted || success == null) return;

  if (success) {
    ref.invalidate(userProvider);
    ref.read(donationsProvider.notifier).imported();
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(success ? t.importSuccess : t.importError)),
  );
}
