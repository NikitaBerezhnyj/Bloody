import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/achievements/domain/achievement_service.dart';
import 'package:bloody/features/achievements/widgets/achievement_ui.dart';
import 'package:bloody/features/donations/data/donation_service.dart';
import 'package:bloody/features/profile/data/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_db.dart';
import 'helpers/fixtures.dart';

void main() {
  useFakeDatabase();

  final t = lookupAppLocalizations(const Locale('en'));
  final thisYear = DateTime.now().year;
  // Matches no holiday and no fixture birthday.
  final ordinaryDay = DateTime(thisYear, 2, 11);

  Future<Set<String>> achieved() async {
    final categories = await AchievementService.getAchievements();
    return {
      for (final achievements in categories.values)
        for (final a in achievements)
          if (a.achieved) a.id,
    };
  }

  Future<void> add(Donation d) => DonationService.addDonation(d);

  test('nothing is achieved without donations', () async {
    expect(await achieved(), isEmpty);
  });

  test('levels follow the number of donations of that type', () async {
    for (var i = 0; i < 3; i++) {
      await add(donation(ordinaryDay));
    }

    expect(await achieved(), {'wholeBlood_1', 'wholeBlood_3'});
  });

  test('every achievement is named in the app language', () async {
    final categories = await AchievementService.getAchievements();
    final cards = [
      for (final achievements in categories.values)
        for (final a in achievements) a.card(t),
    ];

    expect({for (final card in cards) card.title}, hasLength(cards.length));
    expect(
      categories['plasma']!.singleWhere((a) => a.level == 25).card(t).title,
      t.achievementPlasma25,
    );
  });

  test('giving all three types makes a universal donor', () async {
    await add(donation(ordinaryDay));
    await add(donation(ordinaryDay, type: 'donationPlasma'));
    await add(donation(ordinaryDay, type: 'donationPlatelets'));

    expect(await achieved(), contains('universal'));
  });

  test('early bird needs a donation before ten', () async {
    await add(
      donation(ordinaryDay, time: const TimeOfDay(hour: 10, minute: 0)),
    );
    expect(await achieved(), isNot(contains('early_bird')));

    await add(
      donation(ordinaryDay, time: const TimeOfDay(hour: 9, minute: 59)),
    );
    expect(await achieved(), contains('early_bird'));
  });

  test('holiday donor counts public holidays', () async {
    await add(donation(ordinaryDay));
    expect(await achieved(), isNot(contains('holiday_donor')));

    await add(donation(DateTime(thisYear, 6, 14)));
    expect(await achieved(), contains('holiday_donor'));
  });

  test('holiday donor counts the donor\'s birthday', () async {
    await UserService.saveUser(donor(birthday: DateTime(1995, 4, 17)));
    await add(donation(DateTime(thisYear, 4, 17)));

    expect(await achieved(), contains('holiday_donor'));
  });

  test('newly unlocked lists only what the given donation added', () async {
    await add(donation(ordinaryDay));
    await add(donation(ordinaryDay));
    final third = await DonationService.addDonation(donation(ordinaryDay));

    final unlocked = await AchievementService.getNewlyUnlocked(third);

    expect(unlocked.map((a) => a.id), ['wholeBlood_3']);
  });
}
