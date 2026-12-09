import 'dart:ui';

import 'package:bloody/core/constants/app_constants.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:kolo_notifications/kolo_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static const enabledKey = 'reminders_enabled';
  static final _notifications = KoloNotifications();

  static Future<void> init() => _notifications.init();

  static Future<bool> permissionGranted() => _notifications.permissionGranted();

  static Future<bool?> requestPermission() =>
      _notifications.requestPermission();

  static Future<void> _scheduleAll({
    required List<Donation> donations,
    required String locale,
    required SharedPreferences prefs,
    bool clearAll = false,
  }) async {
    if (clearAll) {
      await _notifications.cancelAll();
    }

    if (donations.isEmpty || !(prefs.getBool(enabledKey) ?? true)) return;

    final last = donations.first;
    final cooldown = donationCooldownDays[last.type] ?? 60;

    final lastDateTime = DateTime(
      last.date.year,
      last.date.month,
      last.date.day,
      last.time.hour,
      last.time.minute,
    );

    final rawCooldownDate = lastDateTime.add(Duration(days: cooldown));

    final cooldownDate = DateTime(
      rawCooldownDate.year,
      rawCooldownDate.month,
      rawCooldownDate.day,
      11,
      30,
    );

    final t = lookupAppLocalizations(Locale(locale));
    final channel = KoloChannel(
      id: 'donation_reminders',
      name: t.reminderChannelName,
      description: t.reminderChannelDescription,
    );
    const oneDay = Duration(days: 1);

    for (final (id, title, body, date) in [
      (1, t.soonTitle, t.soonBody, cooldownDate.subtract(oneDay)),
      (2, t.todayTitle, t.todayBody, cooldownDate),
      (3, t.alreadyTitle, t.alreadyBody, cooldownDate.add(oneDay * 5)),
      (4, t.longAgoTitle, t.longAgoBody, cooldownDate.add(oneDay * 100)),
    ]) {
      await _notifications.schedule(
        id: id,
        title: title,
        body: body,
        when: date,
        channel: channel,
      );
    }
  }

  static Future<void> rescheduleAll(
    List<Donation> donations,
    String locale,
    SharedPreferences prefs,
  ) async {
    await _scheduleAll(
      donations: donations,
      locale: locale,
      prefs: prefs,
      clearAll: true,
    );
  }

  // Updating from a build with exact alarms makes the plugin drop what was
  // pending, because the permission is gone.
  static Future<void> restore({
    required List<Donation> donations,
    required String locale,
    required SharedPreferences prefs,
  }) async {
    if (await _notifications.hasPending()) return;

    await _scheduleAll(donations: donations, locale: locale, prefs: prefs);
  }

  static Future<void> rescheduleLocale({
    required List<Donation> donations,
    required String locale,
    required SharedPreferences prefs,
  }) async {
    if (!await _notifications.hasPending()) return;

    await _scheduleAll(donations: donations, locale: locale, prefs: prefs);
  }
}
