import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/providers/locale_provider.dart';
import 'package:bloody/providers/theme_provider.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/backup/data/backup_service.dart';
import 'package:bloody/core/widgets/header.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? _selectedLanguage;

  final Map<String, Locale> supportedLocales = {
    "English": const Locale('en'),
    "Українська": const Locale('uk'),
    "Español": const Locale('es'),
    "Français": const Locale('fr'),
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final currentLocale = Localizations.localeOf(context);
    _selectedLanguage = supportedLocales.entries
        .firstWhere(
          (e) => e.value.languageCode == currentLocale.languageCode,
          orElse: () => supportedLocales.entries.first,
        )
        .key;
  }

  Future<bool> _confirmImport(AppLocalizations t) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.importConfirmTitle),
        content: Text(t.importConfirmContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.importBackup),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    final themeAsync = ref.watch(themeProvider);
    final selectedTheme = themeAsync.value ?? ThemeMode.system;

    return Scaffold(
      appBar: AppHeader(title: t.settingsTitle, showBackButton: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.languageLabel,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedLanguage,
              items: supportedLocales.keys
                  .map(
                    (lang) => DropdownMenuItem(value: lang, child: Text(lang)),
                  )
                  .toList(),
              onChanged: (val) async {
                if (val == null) return;
                setState(() => _selectedLanguage = val);

                await ref
                    .read(localeProvider.notifier)
                    .setLocale(supportedLocales[val]!);
              },
            ),
            const SizedBox(height: 24),
            Text(
              t.themeLabel,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ThemeMode>(
              initialValue: selectedTheme,
              items: [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text(t.systemThemeLabel),
                ),
                DropdownMenuItem(
                  value: ThemeMode.light,
                  child: Text(t.lightThemeLabel),
                ),
                DropdownMenuItem(
                  value: ThemeMode.dark,
                  child: Text(t.darkThemeLabel),
                ),
              ],
              onChanged: (mode) async {
                if (mode == null) return;

                await ref.read(themeProvider.notifier).setTheme(mode);
              },
            ),
            const SizedBox(height: 24),
            Text(
              t.backupTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.upload_file),
                    label: Text(t.exportBackup),
                    onPressed: () async {
                      try {
                        await BackupService.exportBackup(context);
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${t.error}: $e')),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.download),
                    label: Text(t.importBackup),
                    onPressed: () async {
                      if (!await _confirmImport(t)) return;
                      final success = await BackupService.importBackup();
                      if (!context.mounted || success == null) return;
                      if (success) {
                        ref.invalidate(userProvider);
                        ref.invalidate(donationsProvider);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(t.importSuccess)),
                        );
                      } else {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(t.importError)));
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
