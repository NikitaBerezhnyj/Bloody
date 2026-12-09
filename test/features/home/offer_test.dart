import 'package:bloody/features/home/providers/offer_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Offer? next({
    bool donations = false,
    bool profile = false,
    Set<Offer> declined = const {},
  }) => nextOffer(
    hasDonations: donations,
    hasProfile: profile,
    declined: declined,
  );

  test('an empty app offers the restore first', () {
    expect(next(), Offer.restore);
  });

  test('the profile follows once the restore is declined', () {
    expect(next(declined: {Offer.restore}), Offer.profile);
  });

  test('a restore is never offered over existing data', () {
    expect(next(donations: true), Offer.profile);
    expect(next(profile: true), isNull);
  });

  test('a declined offer stays away', () {
    expect(next(donations: true, declined: {Offer.profile}), isNull);
  });
}
