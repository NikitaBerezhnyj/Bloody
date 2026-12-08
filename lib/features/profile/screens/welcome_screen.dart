import 'package:bloody/features/backup/providers/backup_service_provider.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:bloody/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/profile/screens/create_profile_screen.dart';
import 'package:bloody/features/home/screens/home_screen.dart';
import 'package:bloody/features/settings/screens/settings_screen.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    ref.listen(userProvider, (_, next) {
      next.whenData((user) {
        if (user != null) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        }
      });
    });

    return Scaffold(
      appBar: KoloAppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: KoloLocalizations.of(context).settingsTitle,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal:
                KoloSpace.xl + koloGutter(MediaQuery.sizeOf(context).width),
          ),
          child: Column(
            children: [
              const Spacer(flex: 2),

              const KoloMark(BloodyApp.icon, filled: true),
              const SizedBox(height: KoloSpace.md),
              Text(
                'Bloody',
                style: textTheme.displaySmall?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: KoloSpace.sm),
              Text(
                t.welcomeSubtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),

              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
      bottomNavigationBar: KoloBottomAction(
        label: t.createProfile,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateProfileScreen()),
        ),
        secondary: TextButton(
          onPressed: () => _restoreFromBackup(context, ref, t),
          child: Text(t.restoreFromBackup),
        ),
      ),
    );
  }

  Future<void> _restoreFromBackup(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations t,
  ) async {
    final success = await ref.read(backupServiceProvider).importBackup();
    if (!context.mounted || success == null) return;

    if (success) {
      ref.invalidate(userProvider);
      ref.read(donationsProvider.notifier).imported();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.importError)));
    }
  }
}
