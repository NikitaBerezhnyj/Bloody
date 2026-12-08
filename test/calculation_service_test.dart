import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/donations/domain/calculation_service.dart';
import 'package:bloody/features/profile/data/user_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_db.dart';
import 'helpers/fixtures.dart';

void main() {
  useFakeDatabase();

  Future<int> daysLeft(List<Donation> donations) =>
      CalculationService.calculateDaysLeft(donations);

  test('is zero without donations or without a profile', () async {
    expect(await daysLeft([]), 0);
    expect(await daysLeft([donation(daysAgo(1))]), 0);
  });

  test('each type has its own cooldown', () async {
    await UserService.saveUser(donor());

    expect(await daysLeft([donation(daysAgo(10))]), 50);
    expect(await daysLeft([donation(daysAgo(10), type: 'donationPlasma')]), 20);
    expect(
      await daysLeft([donation(daysAgo(4), type: 'donationPlatelets')]),
      10,
    );
    expect(await daysLeft([donation(daysAgo(90))]), 0);
  });

  test('the latest donation sets the cooldown', () async {
    await UserService.saveUser(donor());

    final left = await daysLeft([
      donation(daysAgo(40), type: 'donationPlasma'),
      donation(daysAgo(10)),
    ]);

    expect(left, 50);
  });

  // Across a whole year, so that some of these span a clock change wherever
  // the tests run.
  test('counts calendar days whenever the last donation was', () async {
    await UserService.saveUser(donor());

    for (var ago = 0; ago < 365; ago++) {
      final left = await daysLeft([donation(daysAgo(ago))]);
      expect(left, ago < 60 ? 60 - ago : 0, reason: '$ago days ago');
    }
  });

  List<Donation> wholeBlood(List<int> ago) => [
    for (final n in ago) donation(daysAgo(n)),
  ];

  test('men wait out the year after five whole blood donations', () async {
    await UserService.saveUser(donor());

    expect(await daysLeft(wholeBlood([300, 200, 130, 70])), 0);
    expect(await daysLeft(wholeBlood([300, 240, 180, 120, 70])), 65);
  });

  test('women wait out the year after four', () async {
    await UserService.saveUser(donor(gender: 'female'));

    expect(await daysLeft(wholeBlood([300, 200, 130, 70])), 65);
  });
}
