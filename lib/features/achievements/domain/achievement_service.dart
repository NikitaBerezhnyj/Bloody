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

    final Map<String, List<Donation>> donationsByType = {
      'wholeBlood': donations
          .where((d) => d.type == 'donationWholeBlood')
          .toList(),
      'plasma': donations.where((d) => d.type == 'donationPlasma').toList(),
      'platelets': donations
          .where((d) => d.type == 'donationPlatelets')
          .toList(),
    };

    final Map<String, AchievementCategory> achievements = {};

    achievements['wholeBlood'] = AchievementCategory(
      name: t.donationWholeBlood,
      icon: Icons.bloodtype,
      achievements: _buildAchievementsForType(
        donationsByType['wholeBlood']!.length,
        'wholeBlood',
        t,
      ),
    );

    achievements['plasma'] = AchievementCategory(
      name: t.donationPlasma,
      icon: Icons.opacity,
      achievements: _buildAchievementsForType(
        donationsByType['plasma']!.length,
        'plasma',
        t,
      ),
    );

    achievements['platelets'] = AchievementCategory(
      name: t.donationPlatelets,
      icon: Icons.healing,
      achievements: _buildAchievementsForType(
        donationsByType['platelets']!.length,
        'platelets',
        t,
      ),
    );

    achievements['other'] = AchievementCategory(
      name: t.achievementOtherTitle,
      icon: Icons.emoji_events,
      achievements: _buildSpecialAchievements(
        donations,
        donationsByType,
        user,
        t,
      ),
    );

    return achievements;
  }

  static String _getAchievementDescription(
    AppLocalizations t,
    String type,
    int level,
  ) {
    switch (type) {
      case 'wholeBlood':
        switch (level) {
          case 1:
            return t.achievementWholeBlood1Description;
          case 3:
            return t.achievementWholeBlood3Description;
          case 5:
            return t.achievementWholeBlood5Description;
          case 10:
            return t.achievementWholeBlood10Description;
          case 25:
            return t.achievementWholeBlood25Description;
          case 50:
            return t.achievementWholeBlood50Description;
          case 100:
            return t.achievementWholeBlood100Description;
        }
        break;
      case 'plasma':
        switch (level) {
          case 1:
            return t.achievementPlasma1Description;
          case 3:
            return t.achievementPlasma3Description;
          case 5:
            return t.achievementPlasma5Description;
          case 10:
            return t.achievementPlasma10Description;
          case 25:
            return t.achievementPlasma25Description;
          case 50:
            return t.achievementPlasma50Description;
          case 100:
            return t.achievementPlasma100Description;
        }
        break;
      case 'platelets':
        switch (level) {
          case 1:
            return t.achievementPlatelets1Description;
          case 3:
            return t.achievementPlatelets3Description;
          case 5:
            return t.achievementPlatelets5Description;
          case 10:
            return t.achievementPlatelets10Description;
          case 25:
            return t.achievementPlatelets25Description;
          case 50:
            return t.achievementPlatelets50Description;
          case 100:
            return t.achievementPlatelets100Description;
        }
        break;
    }
    return '';
  }

  static List<Achievement> _buildAchievementsForType(
    int count,
    String type,
    AppLocalizations t,
  ) {
    return levels.map((level) {
      return Achievement(
        id: '${type}_$level',
        title: _getAchievementTitle(t, type, level),
        level: level,
        achieved: count >= level,
        description: _getAchievementDescription(t, type, level),
      );
    }).toList();
  }

  static List<Achievement> _buildSpecialAchievements(
    List<Donation> donations,
    Map<String, List<Donation>> donationsByType,
    User? user,
    AppLocalizations t,
  ) {
    final achievements = <Achievement>[];

    final hasWholeBlood = donationsByType['wholeBlood']!.isNotEmpty;
    final hasPlasma = donationsByType['plasma']!.isNotEmpty;
    final hasPlatelets = donationsByType['platelets']!.isNotEmpty;
    final isUniversal = hasWholeBlood && hasPlasma && hasPlatelets;

    achievements.add(
      Achievement(
        id: 'universal',
        title: t.achievementUniversal,
        achieved: isUniversal,
        description: t.achievementUniversalDescription,
        icon: Icons.all_inclusive,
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
        icon: Icons.celebration,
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
        icon: Icons.wb_sunny,
      ),
    );

    return achievements;
  }

  static String _getAchievementTitle(
    AppLocalizations t,
    String type,
    int level,
  ) {
    switch (type) {
      case 'wholeBlood':
        switch (level) {
          case 1:
            return t.achievementWholeBlood1;
          case 3:
            return t.achievementWholeBlood3;
          case 5:
            return t.achievementWholeBlood5;
          case 10:
            return t.achievementWholeBlood10;
          case 25:
            return t.achievementWholeBlood25;
          case 50:
            return t.achievementWholeBlood50;
          case 100:
            return t.achievementWholeBlood100;
        }
        break;
      case 'plasma':
        switch (level) {
          case 1:
            return t.achievementPlasma1;
          case 3:
            return t.achievementPlasma3;
          case 5:
            return t.achievementPlasma5;
          case 10:
            return t.achievementPlasma10;
          case 25:
            return t.achievementPlasma25;
          case 50:
            return t.achievementPlasma50;
          case 100:
            return t.achievementPlasma100;
        }
        break;
      case 'platelets':
        switch (level) {
          case 1:
            return t.achievementPlatelets1;
          case 3:
            return t.achievementPlatelets3;
          case 5:
            return t.achievementPlatelets5;
          case 10:
            return t.achievementPlatelets10;
          case 25:
            return t.achievementPlatelets25;
          case 50:
            return t.achievementPlatelets50;
          case 100:
            return t.achievementPlatelets100;
        }
        break;
    }
    return '';
  }

  static Future<List<Achievement>> getNewlyUnlocked(
    AppLocalizations t,
    int? excludeId,
  ) async {
    final allDonations = await DonationService.getDonations();
    final user = await UserService.getUser();

    final previousDonations = allDonations
        .where((d) => d.id != excludeId)
        .toList();

    final before = _getAllAchievements(previousDonations, user, t);
    final after = _getAllAchievements(allDonations, user, t);

    final newlyUnlocked = <Achievement>[];

    for (final afterAch in after) {
      final beforeAch = before.firstWhere(
        (b) => b.id == afterAch.id,
        orElse: () =>
            Achievement(id: '', title: '', achieved: false, description: ''),
      );

      if (!beforeAch.achieved && afterAch.achieved) {
        newlyUnlocked.add(afterAch);
      }
    }

    return newlyUnlocked;
  }

  static List<Achievement> _getAllAchievements(
    List<Donation> donations,
    User? user,
    AppLocalizations t,
  ) {
    final byType = {
      'wholeBlood': donations
          .where((d) => d.type == 'donationWholeBlood')
          .toList(),
      'plasma': donations.where((d) => d.type == 'donationPlasma').toList(),
      'platelets': donations
          .where((d) => d.type == 'donationPlatelets')
          .toList(),
    };

    return [
      ..._buildAchievementsForType(
        byType['wholeBlood']!.length,
        'wholeBlood',
        t,
      ),
      ..._buildAchievementsForType(byType['plasma']!.length, 'plasma', t),
      ..._buildAchievementsForType(byType['platelets']!.length, 'platelets', t),
      ..._buildSpecialAchievements(donations, byType, user, t),
    ];
  }
}
