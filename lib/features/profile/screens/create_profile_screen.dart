import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/profile/data/user_service.dart';
import 'package:bloody/core/widgets/header.dart';
import 'package:bloody/features/profile/widgets/profile_form.dart';
import 'package:bloody/features/home/screens/home_screen.dart';
import 'package:bloody/features/settings/screens/settings_screen.dart';

class CreateProfileScreen extends ConsumerWidget {
  const CreateProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppHeader(
        title: t.createProfileTitle,
        showBackButton: true,
        showSettingsButton: true,
        onSettings: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        ),
      ),
      body: ProfileForm(
        onSave: (user) async {
          await UserService.saveUser(user);
          ref.invalidate(userProvider);
          if (!context.mounted) return;
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        },
        fixedButtonAtBottom: true,
      ),
    );
  }
}
