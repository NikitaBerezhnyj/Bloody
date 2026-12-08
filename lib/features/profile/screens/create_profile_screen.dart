import 'package:bloody/features/profile/providers/user_repository_provider.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/profile/widgets/profile_form.dart';
import 'package:bloody/features/home/screens/home_screen.dart';
import 'package:bloody/features/settings/screens/settings_screen.dart';

class CreateProfileScreen extends ConsumerWidget {
  const CreateProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: KoloAppBar(
        title: t.createProfileTitle,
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
      body: ProfileForm(
        onSave: (user) async {
          await ref.read(userRepositoryProvider).saveUser(user);
          ref.invalidate(userProvider);
          if (!context.mounted) return;
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        },
      ),
    );
  }
}
