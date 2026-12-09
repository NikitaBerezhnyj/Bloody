import 'package:bloody/features/donations/providers/donation_repository_provider.dart';
import 'package:bloody/features/profile/providers/user_repository_provider.dart';
import 'package:bloody/app/initial_screen.dart';
import 'package:bloody/core/time/app_lifecycle_provider.dart';
import 'package:bloody/features/home_widget/data/widget_service.dart';
import 'package:bloody/features/reminders/data/notification_service.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

class BloodyApp extends ConsumerWidget {
  const BloodyApp({super.key});

  static const seed = Color(0xFFE53935);
  static const icon = Icons.opacity_rounded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(appLifecycleProvider);
    ref.listen(localeProvider, (_, locale) async {
      final donations = await ref
          .read(donationRepositoryProvider)
          .getDonations();
      await NotificationService.rescheduleLocale(
        donations: donations,
        locale: locale.languageCode,
        prefs: ref.read(sharedPrefsProvider),
      );
      await WidgetService.updateWidget(
        donations: donations,
        user: await ref.read(userRepositoryProvider).getUser(),
        locale: locale.languageCode,
      );
    });

    return const KoloApp(
      title: 'Bloody',
      seed: seed,
      localizationsDelegates: [AppLocalizations.delegate],
      home: InitialScreen(),
    );
  }
}
