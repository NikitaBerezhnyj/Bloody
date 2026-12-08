import 'package:bloody/features/donations/data/donation_service.dart';
import 'package:bloody/features/home/screens/home_screen.dart';
import 'package:bloody/features/home_widget/data/widget_service.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/profile/screens/welcome_screen.dart';
import 'package:bloody/features/reminders/data/notification_service.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

@pragma('vm:entry-point')
Future<void> widgetBackgroundCallback(Uri? uri) async {
  WidgetsFlutterBinding.ensureInitialized();
  await HomeWidget.setAppGroupId('com.nikitaberezhnyj.bloody');
  final donations = await DonationService.getDonations();
  final prefs = await SharedPreferences.getInstance();
  final locale = prefs.getString('locale') ?? 'en';
  await WidgetService.updateWidget(donations: donations, locale: locale);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HomeWidget.registerInteractivityCallback(widgetBackgroundCallback);

  await NotificationService.init();

  await runKoloApp(const BloodyApp());
}

class BloodyApp extends ConsumerWidget {
  const BloodyApp({super.key});

  static const seed = Color(0xFFE53935);
  static const icon = Icons.opacity_rounded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(localeProvider, (_, locale) async {
      final donations = await DonationService.getDonations();
      await NotificationService.rescheduleLocale(
        donations: donations,
        locale: locale.languageCode,
      );
      await WidgetService.updateWidget(
        donations: donations,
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
    final donations = await DonationService.getDonations();
    final locale = ref.read(localeProvider).languageCode;
    await NotificationService.restore(donations: donations, locale: locale);
    await WidgetService.updateWidget(donations: donations, locale: locale);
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
