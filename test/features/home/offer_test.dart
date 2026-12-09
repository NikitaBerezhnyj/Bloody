import 'package:bloody/features/home/providers/offer_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Offer? next({
    bool donations = false,
    bool profile = false,
    bool allowed = false,
    Set<Offer> answered = const {},
  }) => nextOffer(
    hasDonations: donations,
    hasProfile: profile,
    notificationsAllowed: allowed,
    answered: answered,
  );

  test('an empty app offers the restore first', () {
    expect(next(), Offer.restore);
  });

  test('the profile follows once the restore is declined', () {
    expect(next(answered: {Offer.restore}), Offer.profile);
  });

  test('a restore is never offered over existing data', () {
    expect(next(donations: true, allowed: true), Offer.profile);
    expect(next(profile: true), isNull);
  });

  test(
    'reminders wait for a first donation and then come before the profile',
    () {
      expect(next(), isNot(Offer.reminder));
      expect(next(donations: true), Offer.reminder);
      expect(next(donations: true, allowed: true), Offer.profile);
    },
  );

  test('an answered offer stays away', () {
    expect(
      next(donations: true, answered: {Offer.reminder, Offer.profile}),
      isNull,
    );
  });
}
