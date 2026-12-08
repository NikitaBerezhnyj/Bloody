import 'package:flutter/material.dart';
import 'package:bloody/features/achievements/domain/achievement.dart';
import 'package:bloody/features/achievements/domain/achievement_category.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/profile/domain/user.dart';
import 'package:bloody/features/donations/data/donation_service.dart';
import 'package:bloody/features/profile/data/user_service.dart';
import 'package:bloody/l10n/app_localizations.dart';

class AchievementService {
  static const List<int> levels = [1, 3, 5, 10, 25, 50, 100];

  static List<DateTime> _getHolidays(User? user) {
    final now = DateTime.now().year;
    final holidays = [
      DateTime(now, 1, 1), // New Year
      DateTime(now, 3, 8), // International Women's Day
      DateTime(now, 6, 14), // World Blood Donor Day
      DateTime(now, 12, 25), // Christmas
    ];

    if (user != null) {
      holidays.add(DateTime(now, user.birthday.month, user.birthday.day));
    }

    return holidays;
  }

  static Future<Map<String, AchievementCategory>> getAchievements(
    AppLocalizations t,
  ) async {
    final donations = await DonationService.getDonations();
    final user = await UserService.getUser();
    return _categories(donations, user, t);
  }

  static Future<List<Achievement>> getNewlyUnlocked(
    AppLocalizations t,
    int? excludeId,
  ) async {
    final donations = await DonationService.getDonations();
    final user = await UserService.getUser();

    Iterable<Achievement> achieved(List<Donation> donations) => _categories(
      donations,
      user,
      t,
    ).values.expand((c) => c.achievements).where((a) => a.achieved);

    final before = {
      for (final a in achieved([
        for (final d in donations)
          if (d.id != excludeId) d,
      ]))
        a.id,
    };

    return [
      for (final a in achieved(donations))
        if (!before.contains(a.id)) a,
    ];
  }

  static Map<String, AchievementCategory> _categories(
    List<Donation> donations,
    User? user,
    AppLocalizations t,
  ) {
    List<Donation> ofType(String type) =>
        donations.where((d) => d.type == type).toList();

    final wholeBlood = ofType('donationWholeBlood');
    final plasma = ofType('donationPlasma');
    final platelets = ofType('donationPlatelets');

    return {
      'wholeBlood': AchievementCategory(
        name: t.donationWholeBlood,
        achievements: _levelled(
          'wholeBlood',
          Icons.bloodtype_rounded,
          wholeBlood.length,
          [
            (t.achievementWholeBlood1, t.achievementWholeBlood1Description),
            (t.achievementWholeBlood3, t.achievementWholeBlood3Description),
            (t.achievementWholeBlood5, t.achievementWholeBlood5Description),
            (t.achievementWholeBlood10, t.achievementWholeBlood10Description),
            (t.achievementWholeBlood25, t.achievementWholeBlood25Description),
            (t.achievementWholeBlood50, t.achievementWholeBlood50Description),
            (t.achievementWholeBlood100, t.achievementWholeBlood100Description),
          ],
        ),
      ),
      'plasma': AchievementCategory(
        name: t.donationPlasma,
        achievements:
            _levelled('plasma', Icons.opacity_rounded, plasma.length, [
              (t.achievementPlasma1, t.achievementPlasma1Description),
              (t.achievementPlasma3, t.achievementPlasma3Description),
              (t.achievementPlasma5, t.achievementPlasma5Description),
              (t.achievementPlasma10, t.achievementPlasma10Description),
              (t.achievementPlasma25, t.achievementPlasma25Description),
              (t.achievementPlasma50, t.achievementPlasma50Description),
              (t.achievementPlasma100, t.achievementPlasma100Description),
            ]),
      ),
      'platelets': AchievementCategory(
        name: t.donationPlatelets,
        achievements:
            _levelled('platelets', Icons.healing_rounded, platelets.length, [
              (t.achievementPlatelets1, t.achievementPlatelets1Description),
              (t.achievementPlatelets3, t.achievementPlatelets3Description),
              (t.achievementPlatelets5, t.achievementPlatelets5Description),
              (t.achievementPlatelets10, t.achievementPlatelets10Description),
              (t.achievementPlatelets25, t.achievementPlatelets25Description),
              (t.achievementPlatelets50, t.achievementPlatelets50Description),
              (t.achievementPlatelets100, t.achievementPlatelets100Description),
            ]),
      ),
      'other': AchievementCategory(
        name: t.achievementOtherTitle,
        achievements: _buildSpecialAchievements(
          donations,
          isUniversal:
              wholeBlood.isNotEmpty &&
              plasma.isNotEmpty &&
              platelets.isNotEmpty,
          user: user,
          t: t,
        ),
      ),
    };
  }

  /// [texts] holds the title and description of each of [levels], in order.
  static List<Achievement> _levelled(
    String type,
    IconData icon,
    int count,
    List<(String, String)> texts,
  ) => [
    for (final (i, level) in levels.indexed)
      Achievement(
        id: '${type}_$level',
        title: texts[i].$1,
        description: texts[i].$2,
        icon: icon,
        level: level,
        donations: count,
        achieved: count >= level,
      ),
  ];

  static List<Achievement> _buildSpecialAchievements(
    List<Donation> donations, {
    required bool isUniversal,
    required User? user,
    required AppLocalizations t,
  }) {
    final achievements = <Achievement>[];

    achievements.add(
      Achievement(
        id: 'universal',
        title: t.achievementUniversal,
        achieved: isUniversal,
        description: t.achievementUniversalDescription,
        icon: Icons.all_inclusive_rounded,
      ),
    );

    final holidays = _getHolidays(user);

    final hasHolidayDonation = donations.any((donation) {
      final donationDate = donation.date;
      return holidays.any(
        (holiday) =>
            holiday.year == donationDate.year &&
            holiday.month == donationDate.month &&
            holiday.day == donationDate.day,
      );
    });

    achievements.add(
      Achievement(
        id: 'holiday_donor',
        title: t.achievementHolidayDonor,
        achieved: hasHolidayDonation,
        description: t.achievementHolidayDonorDescription,
        icon: Icons.celebration_rounded,
      ),
    );

    final hasEarlyBirdDonation = donations.any((donation) {
      return donation.time.hour < 10;
    });

    achievements.add(
      Achievement(
        id: 'early_bird',
        title: t.achievementEarlyBird,
        achieved: hasEarlyBirdDonation,
        description: t.achievementEarlyBirdDescription,
        icon: Icons.wb_sunny_rounded,
      ),
    );

    return achievements;
  }
}
