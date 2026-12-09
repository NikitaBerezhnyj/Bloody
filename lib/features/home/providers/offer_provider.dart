import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/reminders/data/notification_service.dart';
import 'package:bloody/features/reminders/providers/reminders_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

enum Offer { restore, reminder, profile }

/// One at a time. A restore replaces everything, so it is offered only while
/// there is nothing to replace; it goes first because a backup carries the
/// profile. Reminders wait for a first donation, which is what they remind of.
Offer? nextOffer({
  required bool hasDonations,
  required bool hasProfile,
  required bool notificationsAllowed,
  required Set<Offer> answered,
}) {
  if (!hasDonations && !hasProfile && !answered.contains(Offer.restore)) {
    return Offer.restore;
  }
  if (hasDonations &&
      !notificationsAllowed &&
      !answered.contains(Offer.reminder)) {
    return Offer.reminder;
  }
  if (!hasProfile && !answered.contains(Offer.profile)) return Offer.profile;
  return null;
}

class HomeOffer extends AsyncNotifier<Offer?> {
  static String _key(Offer offer) => 'offer_${offer.name}_answered';

  @override
  Future<Offer?> build() async {
    final user = await ref.watch(userProvider.future);
    final donations = await ref.watch(donationsProvider.future);
    final prefs = ref.read(sharedPrefsProvider);

    return nextOffer(
      hasDonations: donations.isNotEmpty,
      hasProfile: user != null,
      notificationsAllowed: await NotificationService.permissionGranted(),
      answered: {
        for (final offer in Offer.values)
          if (prefs.getBool(_key(offer)) ?? false) offer,
      },
    );
  }

  /// Returns false when the system refused notification permission.
  Future<bool> acceptReminder() async {
    final reminders = ref.read(remindersProvider.notifier);
    final granted = await reminders.setEnabled(true);
    if (!granted) await reminders.setEnabled(false);
    await answer(Offer.reminder);
    return granted;
  }

  Future<void> decline(Offer offer) async {
    // Reminders default to on; without permission that switch would lie.
    if (offer == Offer.reminder) {
      await ref.read(remindersProvider.notifier).setEnabled(false);
    }
    await answer(offer);
  }

  Future<void> answer(Offer offer) async {
    await ref.read(sharedPrefsProvider).setBool(_key(offer), true);
    ref.invalidateSelf();
  }
}

final homeOfferProvider = AsyncNotifierProvider<HomeOffer, Offer?>(
  HomeOffer.new,
);
