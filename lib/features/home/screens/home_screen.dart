import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/features/donations/providers/days_left_provider.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/home_widget/providers/widget_prompt_provider.dart';
import 'package:bloody/app/app.dart';
import 'package:bloody/features/donations/widgets/donation_permission_dialog.dart';
import 'package:bloody/features/home/widgets/nav_card.dart';
import 'package:bloody/features/profile/screens/profile_screen.dart';
import 'package:bloody/features/donations/screens/journal_screen.dart';
import 'package:bloody/features/stats/screens/stats_screen.dart';
import 'package:bloody/features/recommendations/screens/recommendations_screen.dart';
import 'package:bloody/features/donations/screens/add_donation_screen.dart';
import 'package:bloody/features/home/widgets/home_banner.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/settings/screens/settings_screen.dart';
import 'package:bloody/features/achievements/screens/achievements_screen.dart';
import 'package:bloody/features/home_widget/screens/widget_prompt_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final prompt = ref.read(widgetPromptProvider);
      final shouldShow = prompt.shouldShow();
      if (!shouldShow || !mounted) return;

      await prompt.markShown();
      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const WidgetPromptScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final userAsync = ref.watch(userProvider);
    final donationsAsync = ref.watch(donationsProvider);
    final daysLeftAsync = ref.watch(daysLeftProvider);

    final user = userAsync.value;
    final donations = donationsAsync.value ?? [];
    final daysLeft = daysLeftAsync.value ?? 0;

    final hasDonations = donations.isNotEmpty;
    final requiresAgeConfirmation = (user?.age ?? 0) >= 65;
    final userName = user?.name ?? '...';

    UserStats? userStats;
    if (user != null) {
      userStats = UserStats(
        name: user.name,
        age: user.age,
        donationsCount: donations.length,
        daysSinceLastDonation: donations.isNotEmpty
            ? DateTime.now().difference(donations.first.date).inDays
            : 0,
      );
    }

    Future<void> addDonation() async {
      if (user == null) return;

      if (requiresAgeConfirmation) {
        final hasPermission = await showDialog<bool>(
          context: context,
          builder: (_) => const DonationPermissionDialog(),
        );

        if (!context.mounted || hasPermission != true) return;
      }

      if (!context.mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddDonationScreen()),
      );

      if (!context.mounted) return;

      ref.invalidate(donationsProvider);
    }

    return Scaffold(
      appBar: KoloAppBar(
        title: 'Bloody',
        mark: const KoloMark(BloodyApp.icon, size: 32, filled: true),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: KoloLocalizations.of(context).settingsTitle,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
          vertical: KoloSpace.md,
        ),
        children: [
          Text(t.welcomeUser(userName), style: theme.textTheme.headlineMedium),
          const SizedBox(height: KoloSpace.lg),
          HomeBanner(
            daysLeft: daysLeft,
            hasDonations: hasDonations,
            userStats: userStats,
          ),
          const SizedBox(height: KoloSpace.lg),
          if (requiresAgeConfirmation)
            Card(
              color: colorScheme.errorContainer,
              margin: const EdgeInsets.only(bottom: KoloSpace.md),
              child: Padding(
                padding: const EdgeInsets.all(KoloSpace.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_rounded,
                      color: colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: KoloSpace.sm),
                    Expanded(
                      child: Text(
                        t.ageLimitBanner,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          KoloSection(
            children: [
              NavCard(
                icon: Icons.person_rounded,
                label: t.profileTitle,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                ),
              ),
              NavCard(
                icon: Icons.list_alt_rounded,
                label: t.journalTitle,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const JournalScreen()),
                ),
              ),
              NavCard(
                icon: Icons.bar_chart_rounded,
                label: t.statsTitle,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const StatsScreen()),
                ),
              ),
              NavCard(
                icon: Icons.celebration_rounded,
                label: t.achievementsTitle,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                ),
              ),
              NavCard(
                icon: Icons.library_books_rounded,
                label: t.recommendationsTitle,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RecommendationsScreen(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: KoloBottomAction(
        label: daysLeft > 0 ? t.tooEarlyToDonate : t.addDonation,
        icon: Icons.add_rounded,
        onPressed: daysLeft > 0 ? null : addDonation,
      ),
    );
  }
}
