import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/achievements/domain/achievement_service.dart';
import 'package:bloody/features/achievements/widgets/achievement_ui.dart';
import 'package:bloody/features/profile/domain/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixtures.dart';

void main() {
  final t = lookupAppLocalizations(const Locale('en'));
  final thisYear = DateTime.now().year;
  // Matches no holiday and no fixture birthday.
  final ordinaryDay = DateTime(thisYear, 2, 11);

  final donations = <Donation>[];
  User? user;

  setUp(() {
    donations.clear();
    user = null;
  });

  Set<String> achieved() => {
    for (final achievements in AchievementService.categories(
      donations,
      user,
    ).values)
      for (final a in achievements)
        if (a.achieved) a.id,
  };

  void add(Donation d) => donations.add(d);

  test('nothing is achieved without donations', () {
    expect(achieved(), isEmpty);
  });

  test('levels follow the number of donations of that type', () {
    for (var i = 0; i < 3; i++) {
      add(donation(ordinaryDay));
    }

    expect(achieved(), {'wholeBlood_1', 'wholeBlood_3'});
  });

  test('every achievement is named in the app language', () {
    final categories = AchievementService.categories([], null);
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

  test('giving all three types makes a universal donor', () {
    add(donation(ordinaryDay));
    add(donation(ordinaryDay, type: 'donationPlasma'));
    add(donation(ordinaryDay, type: 'donationPlatelets'));

    expect(achieved(), contains('universal'));
  });

  test('early bird needs a donation before ten', () {
    add(donation(ordinaryDay, time: const TimeOfDay(hour: 10, minute: 0)));
    expect(achieved(), isNot(contains('early_bird')));

    add(donation(ordinaryDay, time: const TimeOfDay(hour: 9, minute: 59)));
    expect(achieved(), contains('early_bird'));
  });

  test('holiday donor counts public holidays', () {
    add(donation(ordinaryDay));
    expect(achieved(), isNot(contains('holiday_donor')));

    add(donation(DateTime(thisYear, 6, 14)));
    expect(achieved(), contains('holiday_donor'));
  });

  test('holiday donor counts the donor\'s birthday', () {
    user = donor(birthday: DateTime(1995, 4, 17));
    add(donation(DateTime(thisYear, 4, 17)));

    expect(achieved(), contains('holiday_donor'));
  });

  test('newly unlocked lists only what the given donation added', () {
    for (var id = 1; id <= 3; id++) {
      add(donation(ordinaryDay, id: id));
    }

    final unlocked = AchievementService.newlyUnlocked(donations, null, 3);

    expect(unlocked.map((a) => a.id), ['wholeBlood_3']);
  });
}
