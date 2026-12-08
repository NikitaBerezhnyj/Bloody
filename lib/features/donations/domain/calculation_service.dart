import 'package:bloody/core/constants/app_constants.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/profile/data/user_service.dart';
import 'package:bloody/core/utils/date_formatters.dart';

class CalculationService {
  static const int maxWholeBloodMale = 5;
  static const int maxWholeBloodFemale = 4;
  static const int maxAgeForDonation = 65;

  static const String wholeBloodType = "donationWholeBlood";

  static DateTime _daysAfter(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static Future<int> calculateDaysLeft(List<Donation> donations) async {
    if (donations.isEmpty) return 0;

    final user = await UserService.getUser();
    if (user == null) return 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    donations.sort((a, b) => b.date.compareTo(a.date));
    final lastDonation = donations.first;
    final lastDate = normalizeDate(lastDonation.date);

    final cooldownDays = donationCooldownDays[lastDonation.type] ?? 60;

    final nextByType = _daysAfter(lastDate, cooldownDays);

    final oneYearAgo = _daysAfter(today, -365);

    final wholeBloodDonations = donations
        .where(
          (d) =>
              d.type == wholeBloodType &&
              normalizeDate(d.date).isAfter(oneYearAgo),
        )
        .toList();

    final maxWholeBlood = user.gender == 'female'
        ? maxWholeBloodFemale
        : maxWholeBloodMale;

    DateTime? nextByYearLimit;

    if (wholeBloodDonations.length >= maxWholeBlood) {
      final oldest = wholeBloodDonations.reduce(
        (a, b) => normalizeDate(a.date).isBefore(b.date) ? a : b,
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
