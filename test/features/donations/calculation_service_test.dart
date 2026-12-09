import 'package:bloody/features/profile/domain/user.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/donations/domain/calculation_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  int daysLeft(List<Donation> donations, [User? user]) =>
      CalculationService.calculateDaysLeft(donations, user ?? donor(), today());

  test('is zero without donations', () {
    expect(daysLeft([]), 0);
  });

  test('without a profile the cooldown still counts', () {
    expect(
      CalculationService.calculateDaysLeft(
        [donation(daysAgo(1))],
        null,
        today(),
      ),
      59,
    );
  });

  test('without a profile the lower yearly limit applies', () {
    expect(CalculationService.wholeBloodLimit(null), 4);
    expect(CalculationService.wholeBloodLimit(donor(gender: 'female')), 4);
    expect(CalculationService.wholeBloodLimit(donor()), 5);
  });

  test('each type has its own cooldown', () {
    expect(daysLeft([donation(daysAgo(10))]), 50);
    expect(daysLeft([donation(daysAgo(10), type: 'donationPlasma')]), 20);
    expect(daysLeft([donation(daysAgo(4), type: 'donationPlatelets')]), 10);
    expect(daysLeft([donation(daysAgo(90))]), 0);
  });

  test('the latest donation sets the cooldown', () {
    final left = daysLeft([
      donation(daysAgo(40), type: 'donationPlasma'),
      donation(daysAgo(10)),
    ]);

    expect(left, 50);
  });

  // Across a whole year, so that some of these span a clock change wherever
  // the tests run.
  test('counts calendar days whenever the last donation was', () {
    for (var ago = 0; ago < 365; ago++) {
      final left = daysLeft([donation(daysAgo(ago))]);
      expect(left, ago < 60 ? 60 - ago : 0, reason: '$ago days ago');
    }
  });

  List<Donation> wholeBlood(List<int> ago) => [
    for (final n in ago) donation(daysAgo(n)),
  ];

  test('men wait out the year after five whole blood donations', () {
    expect(daysLeft(wholeBlood([300, 200, 130, 70])), 0);
    expect(daysLeft(wholeBlood([300, 240, 180, 120, 70])), 65);
  });

  test('women wait out the year after four', () {
    final left = daysLeft(
      wholeBlood([300, 200, 130, 70]),
      donor(gender: 'female'),
    );

    expect(left, 65);
  });

  test('the date it opens is a calendar day, also across a clock change', () {
    final today = DateTime(2026, 10, 20);

    expect(CalculationService.availableOn(today, 10), DateTime(2026, 10, 30));
    expect(CalculationService.availableOn(today, 60), DateTime(2026, 12, 19));
  });
}
