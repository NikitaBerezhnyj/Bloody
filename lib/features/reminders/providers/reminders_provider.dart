import 'package:bloody/features/donations/providers/donation_repository_provider.dart';
import 'package:bloody/features/reminders/data/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

class RemindersNotifier extends Notifier<bool> {
  @override
  bool build() =>
      ref.read(sharedPrefsProvider).getBool(NotificationService.enabledKey) ??
      true;

  /// Returns false when the system refused notification permission.
  Future<bool> setEnabled(bool enabled) async {
    if (enabled && await NotificationService.requestPermission() == false) {
      return false;
    }
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setBool(NotificationService.enabledKey, enabled);
    state = enabled;
    await NotificationService.rescheduleAll(
      await ref.read(donationRepositoryProvider).getDonations(),
      ref.read(localeProvider).languageCode,
      prefs,
    );
    return true;
  }
}

final remindersProvider = NotifierProvider<RemindersNotifier, bool>(
  RemindersNotifier.new,
);
