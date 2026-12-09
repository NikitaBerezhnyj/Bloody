import 'package:bloody/features/reminders/data/notification_service.dart';
import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/fixtures.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final calls = <MethodCall>[];
  late SharedPreferences prefs;

  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.UTC);
    AndroidFlutterLocalNotificationsPlugin.registerWith();
  });

  setUp(() async {
    calls.clear();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          return call.method == 'pendingNotificationRequests' ? [] : null;
        });
  });

  Iterable<MethodCall> schedules() =>
      calls.where((c) => c.method == 'zonedSchedule');

  /// The day each reminder fires, by notification id.
  Map<int, DateTime> scheduledDays() => {
    for (final call in schedules())
      call.arguments['id'] as int: DateUtils.dateOnly(
        DateTime.parse(
          call.arguments['scheduledDateTimeISO8601'] as String,
        ).toLocal(),
      ),
  };

  test('schedules the four reminders around the end of the cooldown', () async {
    await NotificationService.rescheduleAll(
      [donation(daysAgo(10))],
      'en',
      prefs,
    );

    expect(calls.first.method, 'cancelAll');
    expect(scheduledDays(), {
      1: daysAgo(-49),
      2: daysAgo(-50),
      3: daysAgo(-55),
      4: daysAgo(-150),
    });
  });

  test('skips the reminders whose moment has passed', () async {
    await NotificationService.rescheduleAll(
      [donation(daysAgo(63))],
      'en',
      prefs,
    );

    expect(scheduledDays(), {3: daysAgo(-2), 4: daysAgo(-97)});
  });

  test('writes the reminders in the chosen language', () async {
    await NotificationService.rescheduleAll(
      [donation(daysAgo(10))],
      'uk',
      prefs,
    );

    expect(
      schedules().first.arguments['title'],
      'Незабаром можна здавати кров',
    );
  });

  test('without donations only clears', () async {
    await NotificationService.rescheduleAll([], 'en', prefs);

    expect(calls.map((c) => c.method), ['cancelAll']);
  });

  test('a language change adds nothing when nothing is pending', () async {
    await NotificationService.rescheduleLocale(
      donations: [donation(daysAgo(10))],
      locale: 'uk',
      prefs: prefs,
    );

    expect(schedules(), isEmpty);
  });

  test('asks for no exact alarm', () async {
    await NotificationService.rescheduleAll(
      [donation(daysAgo(10))],
      'en',
      prefs,
    );

    expect(
      schedules().map((c) => c.arguments['platformSpecifics']['scheduleMode']),
      everyElement('inexactAllowWhileIdle'),
    );
  });

  test('restores the reminders an update has dropped', () async {
    await NotificationService.restore(
      donations: [donation(daysAgo(10))],
      locale: 'en',
      prefs: prefs,
    );

    expect(scheduledDays().keys, [1, 2, 3, 4]);
    expect(calls.map((c) => c.method), isNot(contains('cancelAll')));
  });

  test('restoring leaves pending reminders alone', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          return call.method == 'pendingNotificationRequests'
              ? [
                  {'id': 2},
                ]
              : null;
        });

    await NotificationService.restore(
      donations: [donation(daysAgo(10))],
      locale: 'en',
      prefs: prefs,
    );

    expect(schedules(), isEmpty);
  });

  test('schedules nothing while reminders are off', () async {
    await prefs.setBool(NotificationService.enabledKey, false);

    await NotificationService.rescheduleAll(
      [donation(daysAgo(10))],
      'en',
      prefs,
    );
    await NotificationService.restore(
      donations: [donation(daysAgo(10))],
      locale: 'en',
      prefs: prefs,
    );

    expect(schedules(), isEmpty);
    expect(calls.map((c) => c.method), contains('cancelAll'));
  });
}
