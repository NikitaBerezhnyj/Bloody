import 'package:bloody/core/db/app_database.dart';
import 'package:bloody/core/providers/database_provider.dart';
import 'package:bloody/features/home/providers/navigation_provider.dart';
import 'package:bloody/features/home_widget/data/widget_service.dart';
import 'package:bloody/features/home_widget/providers/widget_prompt_provider.dart';
import 'package:bloody/features/reminders/data/notification_service.dart';
import 'package:bloody/features/backup/providers/backup_service_provider.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/reminders/providers/reminders_provider.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => const KoloSettingsScreen(
    sections: [_RemindersSection(), _BackupSection(), _DeleteDataSection()],
  );
}

class _RemindersSection extends ConsumerWidget {
  const _RemindersSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    return KoloSection(
      title: t.remindersLabel,
      children: [
        SwitchListTile(
          title: Text(t.remindersSwitch),
          subtitle: Text(t.remindersHint),
          value: ref.watch(remindersProvider),
          onChanged: (on) async {
            final ok = await ref
                .read(remindersProvider.notifier)
                .setEnabled(on);
            if (!ok && context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(t.notificationsBlocked)));
            }
          },
        ),
      ],
    );
  }
}

class _BackupSection extends ConsumerWidget {
  const _BackupSection();

  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations t,
  ) async {
    try {
      await ref.read(backupServiceProvider).exportBackup();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.exportError)));
    }
  }

  Future<void> _import(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations t,
  ) async {
    final confirmed = await showKoloConfirm(
      context,
      title: t.importConfirmTitle,
      message: t.importConfirmContent,
      confirmLabel: t.importBackup,
    );
    if (!confirmed) return;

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    return KoloSection(
      title: t.backupTitle,
      children: [
        ListTile(
          leading: const Icon(Icons.upload_file_rounded),
          title: Text(t.exportBackup),
          onTap: () => _export(context, ref, t),
        ),
        ListTile(
          leading: const Icon(Icons.download_rounded),
          title: Text(t.importBackup),
          onTap: () => _import(context, ref, t),
        ),
      ],
    );
  }
}

class _DeleteDataSection extends ConsumerWidget {
  const _DeleteDataSection();

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final confirmed = await showKoloConfirm(
      context,
      title: t.deleteAllDataTitle,
      message: t.deleteAllDataContent,
      confirmLabel: t.deleteAllData,
      destructive: true,
    );
    if (!confirmed) return;

    final locale = ref.read(localeProvider).languageCode;
    final prompt = ref.read(widgetPromptProvider);
    final prefs = ref.read(sharedPrefsProvider);
    final database = ref.read(databaseProvider);

    await clearAppData(await database);
    await prompt.cleanShown();
    await NotificationService.rescheduleAll(const [], locale, prefs);
    await WidgetService.updateWidget(donations: [], user: null, locale: locale);

    ref.invalidate(userProvider);
    ref.invalidate(donationsProvider);
    ref.invalidate(appTabProvider);
    ref.invalidate(progressViewProvider);
    if (!context.mounted) return;

    // The start screen swaps to the welcome screen once the user is gone.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final error = Theme.of(context).colorScheme.error;

    return KoloSection(
      children: [
        ListTile(
          leading: Icon(Icons.delete_forever_rounded, color: error),
          title: Text(t.deleteAllData, style: TextStyle(color: error)),
          onTap: () => _deleteAll(context, ref),
        ),
      ],
    );
  }
}
