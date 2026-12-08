import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/backup/data/backup_service.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/core/widgets/button.dart';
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
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          children: [
            const Spacer(flex: 2),

            Icon(Icons.opacity, color: colorScheme.primary, size: 72),
            const SizedBox(height: 16),
            Text(
              'Bloody',
              style: textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t.welcomeSubtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),

            const Spacer(flex: 2),

            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                label: t.createProfile,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CreateProfileScreen(),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlineButton(
                onPressed: () => _restoreFromBackup(context, ref, t),
                label: t.restoreFromBackup,
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }

  Future<void> _restoreFromBackup(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations t,
  ) async {
    final success = await BackupService.importBackup();
    if (!context.mounted || success == null) return;

    if (success) {
      ref.invalidate(userProvider);
      ref.invalidate(donationsProvider);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t.importError)));
    }
  }
}
