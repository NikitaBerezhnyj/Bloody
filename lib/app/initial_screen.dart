import 'package:bloody/features/donations/providers/donation_repository_provider.dart';
import 'package:bloody/features/profile/providers/user_repository_provider.dart';
import 'package:bloody/features/home/screens/home_screen.dart';
import 'package:bloody/features/home_widget/data/widget_service.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/profile/screens/welcome_screen.dart';
import 'package:bloody/features/reminders/data/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

class InitialScreen extends ConsumerStatefulWidget {
  const InitialScreen({super.key});

  @override
  ConsumerState<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends ConsumerState<InitialScreen> {
  @override
  void initState() {
    super.initState();
    _refreshOnStart();
  }

  Future<void> _refreshOnStart() async {
    final prefs = ref.read(sharedPrefsProvider);
    final donations = await ref.read(donationRepositoryProvider).getDonations();
    final locale = ref.read(localeProvider).languageCode;
    await NotificationService.restore(
      donations: donations,
      locale: locale,
      prefs: prefs,
    );
    await WidgetService.updateWidget(
      donations: donations,
      user: await ref.read(userRepositoryProvider).getUser(),
      locale: locale,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);

    return userAsync.when(
      loading: () => const Scaffold(),
      error: (_, _) => Scaffold(
        body: KoloErrorState(onRetry: () => ref.invalidate(userProvider)),
      ),
      data: (user) => user == null ? const WelcomeScreen() : const HomeScreen(),
    );
  }
}
