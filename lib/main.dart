import 'package:bloody/providers/locale_provider.dart';
import 'package:bloody/providers/theme_provider.dart';
import 'package:bloody/screens/splash_screen.dart';
import 'package:bloody/features/profile/screens/welcome_screen.dart';
import 'package:bloody/features/donations/data/donation_service.dart';
import 'package:bloody/features/reminders/data/notification_service.dart';
import 'package:bloody/features/home_widget/data/widget_service.dart';
import 'package:bloody/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/home/screens/home_screen.dart';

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

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(
    // Riverpod 3 retries failed providers by default; keep errors immediate.
    ProviderScope(retry: (_, _) => null, child: const BloodyApp()),
  );
}

class BloodyApp extends ConsumerWidget {
  const BloodyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeAsync = ref.watch(localeProvider);
    final themeAsync = ref.watch(themeProvider);

    final locale = localeAsync.value;
    final themeMode = themeAsync.value ?? ThemeMode.system;

    return MaterialApp(
      title: 'Bloody',
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [
        Locale('en'),
        Locale('uk'),
        Locale('es'),
        Locale("fr"),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const InitialScreen(),
    );
  }
}

class InitialScreen extends ConsumerStatefulWidget {
  const InitialScreen({super.key});

  @override
  ConsumerState<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends ConsumerState<InitialScreen> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _updateWidgetOnStart();
  }

  Future<void> _updateWidgetOnStart() async {
    final donations = await DonationService.getDonations();

    final prefs = await SharedPreferences.getInstance();
    final locale = prefs.getString('locale') ?? 'en';

    await WidgetService.updateWidget(donations: donations, locale: locale);
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return SplashScreen(onFinish: () => setState(() => _showSplash = false));
    }

    final userAsync = ref.watch(userProvider);

    return userAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(
        body: Center(child: Text('${AppLocalizations.of(context)!.error}: $e')),
      ),
      data: (user) => user == null ? const WelcomeScreen() : const HomeScreen(),
    );
  }
}
