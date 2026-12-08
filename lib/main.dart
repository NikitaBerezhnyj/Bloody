import 'package:bloody/core/db/app_database.dart';
import 'package:bloody/features/donations/data/donation_repository.dart';
import 'package:bloody/features/profile/data/user_repository.dart';
import 'package:bloody/app/app.dart';
import 'package:bloody/features/home_widget/data/widget_service.dart';
import 'package:bloody/features/reminders/data/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

@pragma('vm:entry-point')
Future<void> widgetBackgroundCallback(Uri? uri) async {
  WidgetsFlutterBinding.ensureInitialized();
  await HomeWidget.setAppGroupId('com.nikitaberezhnyj.bloody');
  final database = openAppDatabase();
  final donations = await DonationRepository(database).getDonations();
  final prefs = await SharedPreferences.getInstance();
  await WidgetService.updateWidget(
    donations: donations,
    user: await UserRepository(database).getUser(),
    locale: koloLanguageCode(prefs),
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HomeWidget.registerInteractivityCallback(widgetBackgroundCallback);

  await NotificationService.init();

  await runKoloApp(const BloodyApp());
}
