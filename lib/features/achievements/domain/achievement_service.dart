import 'package:flutter/material.dart';
import 'package:bloody/features/achievements/domain/achievement.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/profile/domain/user.dart';
import 'package:bloody/features/donations/data/donation_service.dart';
import 'package:bloody/features/profile/data/user_service.dart';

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

  /// The achievements of each category, in the order they are shown.
  static Future<Map<String, List<Achievement>>> getAchievements() async {
    final donations = await DonationService.getDonations();
    final user = await UserService.getUser();
    return _categories(donations, user);
  }

  static Future<List<Achievement>> getNewlyUnlocked(int? excludeId) async {
    final donations = await DonationService.getDonations();
    final user = await UserService.getUser();

    Iterable<Achievement> achieved(List<Donation> donations) => _categories(
      donations,
      user,
    ).values.expand((list) => list).where((a) => a.achieved);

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

  static Map<String, List<Achievement>> _categories(
    List<Donation> donations,
    User? user,
  ) {
    List<Donation> ofType(String type) =>
        donations.where((d) => d.type == type).toList();

    final wholeBlood = ofType('donationWholeBlood');
    final plasma = ofType('donationPlasma');
    final platelets = ofType('donationPlatelets');

    return {
      'wholeBlood': _levelled(
        'wholeBlood',
        Icons.bloodtype_rounded,
        wholeBlood.length,
      ),
      'plasma': _levelled('plasma', Icons.opacity_rounded, plasma.length),
      'platelets': _levelled(
        'platelets',
        Icons.healing_rounded,
        platelets.length,
      ),
      'other': _buildSpecialAchievements(
        donations,
        isUniversal:
            wholeBlood.isNotEmpty && plasma.isNotEmpty && platelets.isNotEmpty,
        user: user,
      ),
    };
  }

  static List<Achievement> _levelled(String type, IconData icon, int count) => [
    for (final level in levels)
      Achievement(
        id: '${type}_$level',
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
  }) {
    final achievements = <Achievement>[];

    achievements.add(
      Achievement(
        id: 'universal',
        achieved: isUniversal,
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
        achieved: hasHolidayDonation,
        icon: Icons.celebration_rounded,
      ),
    );

    final hasEarlyBirdDonation = donations.any((donation) {
      return donation.time.hour < 10;
    });

    achievements.add(
      Achievement(
        id: 'early_bird',
        achieved: hasEarlyBirdDonation,
        icon: Icons.wb_sunny_rounded,
      ),
    );

    return achievements;
  }
}
