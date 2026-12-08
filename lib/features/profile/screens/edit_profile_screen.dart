import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/profile/domain/user.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/profile/data/user_service.dart';
import 'package:bloody/core/widgets/header.dart';
import 'package:bloody/features/profile/widgets/profile_form.dart';

class EditProfileScreen extends ConsumerWidget {
  final User user;

  const EditProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppHeader(title: t.profileTitle, showBackButton: true),
      body: ProfileForm(
        initialUser: user,
        onSave: (updatedUser) async {
          await UserService.saveUser(updatedUser);
          ref.invalidate(userProvider);
          if (!context.mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(t.profileUpdated)));
          Navigator.pop(context);
        },
      ),
    );
  }
}
