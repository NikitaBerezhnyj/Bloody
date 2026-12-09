import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/core/constants/app_constants.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/core/utils/format.dart';
import 'package:bloody/core/widgets/detail_row.dart';
import 'package:bloody/features/profile/screens/edit_profile_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final userAsync = ref.watch(userProvider);

    final user = userAsync.value;

    return Scaffold(
      appBar: KoloAppBar(
        title: t.profileTitle,
        actions: [
          if (user != null)
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              tooltip: t.editProfile,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditProfileScreen(user: user),
                ),
              ),
            ),
        ],
      ),
      body: KoloAsyncView(
        value: userAsync,
        loading: const KoloListSkeleton(),
        onRetry: () => ref.invalidate(userProvider),
        data: (user) {
          if (user == null) {
            return KoloEmptyState(
              icon: Icons.person_rounded,
              title: t.profileOfferTitle,
              message: t.profileOfferBody,
              action: FilledButton.tonal(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                ),
                child: Text(t.profileOfferAccept),
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
              vertical: KoloSpace.md,
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: user.bloodType == null
                      ? Icon(Icons.person_rounded, color: colorScheme.primary)
                      : Text(
                          user.bloodType!,
                          style: textTheme.headlineSmall?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                ),
                const SizedBox(height: KoloSpace.xl),
                KoloSection(
                  children: [
                    DetailRow(
                      icon: Icons.cake_rounded,
                      label: t.birthdayLabel,
                      value: formatDate(context, user.birthday),
                    ),
                    DetailRow(
                      icon: Icons.person_outline_rounded,
                      label: t.genderLabel,
                      value: user.gender == 'male' ? t.male : t.female,
                    ),
                    if (user.bloodType != null)
                      DetailRow(
                        icon: Icons.bloodtype_rounded,
                        label: t.bloodTypeLabel,
                        value: bloodTypeLabel(user.bloodType!),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
