import 'package:bloody/features/donations/data/donation_service.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/reminders/data/notification_service.dart';
import 'package:bloody/features/reminders/providers/reminders_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'helpers/fake_db.dart';
import 'helpers/fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useFakeDatabase();

  final calls = <String>[];
  var granted = true;
  late SharedPreferences prefs;
  late ProviderContainer container;

  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
    AndroidFlutterLocalNotificationsPlugin.registerWith();
  });

  setUp(() async {
    calls.clear();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer.test(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async {
            calls.add(call.method);
            return call.method == 'requestNotificationsPermission'
                ? granted
                : null;
          },
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('home_widget'),
          (_) async => true,
        );
    await DonationService.addDonation(donation(daysAgo(10)));
  });

  Future<bool> setEnabled(bool on) =>
      container.read(remindersProvider.notifier).setEnabled(on);

  test('turning reminders off cancels them and is kept', () async {
    await setEnabled(false);

    expect(calls, ['cancelAll']);
    expect(prefs.getBool(NotificationService.enabledKey), isFalse);
  });

  test('turning them on schedules them again', () async {
    granted = true;
    await setEnabled(false);
    calls.clear();

    expect(await setEnabled(true), isTrue);

    expect(calls.where((c) => c == 'zonedSchedule'), hasLength(4));
  });

  test('a refused permission leaves them off', () async {
    await setEnabled(false);
    granted = false;

    expect(await setEnabled(true), isFalse);

    expect(container.read(remindersProvider), isFalse);
  });

  Future<void> save() =>
      container.read(donationsProvider.notifier).add(donation(daysAgo(1)));

  test('saving a donation asks for the permission', () async {
    await save();

    expect(calls, contains('requestNotificationsPermission'));
  });

  test('saving with reminders off asks for nothing', () async {
    await setEnabled(false);
    calls.clear();

    await save();

    expect(calls, isNot(contains('requestNotificationsPermission')));
  });
}
