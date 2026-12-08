import 'package:bloody/features/profile/data/user_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/donations/data/donation_service.dart';
import 'package:bloody/features/reminders/data/notification_service.dart';
import 'package:bloody/features/reminders/providers/reminders_provider.dart';
import 'package:bloody/features/home_widget/data/widget_service.dart';

class DonationsNotifier extends AsyncNotifier<List<Donation>> {
  @override
  Future<List<Donation>> build() => DonationService.getDonations();

  Future<int> add(Donation donation) async {
    final id = await DonationService.addDonation(donation);
    ref.invalidateSelf();
    await _reschedule(askPermission: true);
    return id;
  }

  Future<void> imported() async {
    ref.invalidateSelf();
    await _reschedule(askPermission: true);
  }

  Future<void> edit(Donation donation) async {
    await DonationService.updateDonation(donation);
    ref.invalidateSelf();
    await _reschedule();
  }

  Future<void> delete(int id) async {
    final current = state.value;
    if (current != null) {
      state = AsyncData(current.where((d) => d.id != id).toList());
    }

    await DonationService.deleteDonation(id);
    await _reschedule();
  }

  Future<void> _reschedule({bool askPermission = false}) async {
    final donations = await DonationService.getDonations();
    final locale = ref.read(localeProvider).languageCode;
    final prefs = ref.read(sharedPrefsProvider);
    await NotificationService.rescheduleAll(donations, locale, prefs);
    await WidgetService.updateWidget(
      donations: donations,
      user: await UserService.getUser(),
      locale: locale,
    );
    // Asked here, where there is something to be reminded of, not at launch.
    if (askPermission && donations.isNotEmpty && ref.read(remindersProvider)) {
      await NotificationService.requestPermission();
    }
  }
}

final donationsProvider =
    AsyncNotifierProvider<DonationsNotifier, List<Donation>>(
      DonationsNotifier.new,
    );
