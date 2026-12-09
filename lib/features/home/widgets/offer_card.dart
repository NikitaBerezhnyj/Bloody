import 'package:bloody/features/backup/widgets/import_backup.dart';
import 'package:bloody/features/home/providers/offer_provider.dart';
import 'package:bloody/features/profile/screens/edit_profile_screen.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

class HomeOfferCard extends ConsumerWidget {
  final Offer offer;

  const HomeOfferCard({super.key, required this.offer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    final (icon, title, body, accept, onAccept) = switch (offer) {
      Offer.restore => (
        Icons.file_open_rounded,
        t.restoreOfferTitle,
        t.restoreOfferBody,
        t.restoreFromBackup,
        () => importBackup(context, ref, confirm: false),
      ),
      Offer.reminder => (
        Icons.notifications_none_rounded,
        t.reminderOfferTitle,
        t.reminderOfferBody,
        t.reminderOfferAccept,
        () async {
          final granted = await ref
              .read(homeOfferProvider.notifier)
              .acceptReminder();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                granted ? t.reminderOfferDone : t.notificationsBlocked,
              ),
            ),
          );
        },
      ),
      Offer.profile => (
        Icons.person_rounded,
        t.profileOfferTitle,
        t.profileOfferBody,
        t.profileOfferAccept,
        () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EditProfileScreen()),
        ),
      ),
    };

    return KoloOfferCard(
      icon: icon,
      title: title,
      body: body,
      acceptLabel: accept,
      onAccept: onAccept,
      declineLabel: t.notNow,
      onDecline: () => ref.read(homeOfferProvider.notifier).decline(offer),
    );
  }
}
