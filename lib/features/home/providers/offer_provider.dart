import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

enum Offer { restore, profile }

/// One at a time. A restore replaces everything, so it is offered only while
/// there is nothing to replace; it goes first because a backup carries the
/// profile.
Offer? nextOffer({
  required bool hasDonations,
  required bool hasProfile,
  required Set<Offer> declined,
}) {
  if (!hasDonations && !hasProfile && !declined.contains(Offer.restore)) {
    return Offer.restore;
  }
  if (!hasProfile && !declined.contains(Offer.profile)) return Offer.profile;
  return null;
}

class HomeOffer extends Notifier<Offer?> {
  static String _key(Offer offer) => 'offer_${offer.name}_declined';

  @override
  Offer? build() {
    final user = ref.watch(userProvider);
    final donations = ref.watch(donationsProvider);
    if (!user.hasValue || !donations.hasValue) return null;

    final prefs = ref.read(sharedPrefsProvider);
    return nextOffer(
      hasDonations: donations.requireValue.isNotEmpty,
      hasProfile: user.requireValue != null,
      declined: {
        for (final offer in Offer.values)
          if (prefs.getBool(_key(offer)) ?? false) offer,
      },
    );
  }

  Future<void> decline(Offer offer) async {
    await ref.read(sharedPrefsProvider).setBool(_key(offer), true);
    ref.invalidateSelf();
  }
}

final homeOfferProvider = NotifierProvider<HomeOffer, Offer?>(HomeOffer.new);
