import 'package:bloody/features/profile/domain/user.dart';
import 'package:bloody/core/constants/app_constants.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:flutter/material.dart' show DateUtils;

class CalculationService {
  static const int maxWholeBloodMale = 5;
  static const int maxWholeBloodFemale = 4;
  static const int maxAgeForDonation = 65;

  static const String wholeBloodType = "donationWholeBlood";

  static DateTime _daysAfter(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static int wholeBloodLimit(User user) =>
      user.gender == 'female' ? maxWholeBloodFemale : maxWholeBloodMale;

  static List<Donation> wholeBloodInLastYear(List<Donation> donations) {
    final now = DateTime.now();
    final oneYearAgo = _daysAfter(DateTime(now.year, now.month, now.day), -365);
    return donations
        .where(
          (d) =>
              d.type == wholeBloodType &&
              DateUtils.dateOnly(d.date).isAfter(oneYearAgo),
        )
        .toList();
  }

  static int calculateDaysLeft(List<Donation> donations, User? user) {
    if (donations.isEmpty || user == null) return 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final lastDonation = donations.reduce(
      (a, b) => b.date.isAfter(a.date) ? b : a,
    );
    final lastDate = DateUtils.dateOnly(lastDonation.date);

    final cooldownDays = donationCooldownDays[lastDonation.type] ?? 60;

    final nextByType = _daysAfter(lastDate, cooldownDays);

    final wholeBloodDonations = wholeBloodInLastYear(donations);
    final maxWholeBlood = wholeBloodLimit(user);

    DateTime? nextByYearLimit;

    if (wholeBloodDonations.length >= maxWholeBlood) {
      final oldest = wholeBloodDonations.reduce(
        (a, b) => DateUtils.dateOnly(a.date).isBefore(b.date) ? a : b,
      );

      nextByYearLimit = _daysAfter(oldest.date, 365);
    }

    final candidateDates = [nextByType];

    if (nextByYearLimit != null) {
      candidateDates.add(nextByYearLimit);
    }

    final nextPossibleDate = candidateDates.reduce(
      (a, b) => a.isAfter(b) ? a : b,
    );

    // In UTC every day is 24 hours long; local days differ at clock changes.
    final daysLeft = DateTime.utc(
      nextPossibleDate.year,
      nextPossibleDate.month,
      nextPossibleDate.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;

    return daysLeft > 0 ? daysLeft : 0;
  }
}
