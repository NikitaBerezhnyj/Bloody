import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/features/donations/providers/days_left_provider.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:bloody/features/home_widget/providers/widget_prompt_provider.dart';
import 'package:bloody/app/app.dart';
import 'package:bloody/features/donations/widgets/donation_permission_dialog.dart';
import 'package:bloody/features/profile/screens/profile_screen.dart';
import 'package:bloody/features/recommendations/screens/recommendations_screen.dart';
import 'package:bloody/features/donations/screens/add_donation_screen.dart';
import 'package:bloody/features/home/widgets/donation_countdown.dart';
import 'package:bloody/features/home/providers/offer_provider.dart';
import 'package:bloody/features/home/widgets/last_donation_card.dart';
import 'package:bloody/features/home/widgets/offer_card.dart';
import 'package:bloody/features/home/widgets/prepare_card.dart';
import 'package:bloody/core/time/time_service_provider.dart';
import 'package:bloody/core/utils/format.dart';
import 'package:bloody/features/donations/domain/calculation_service.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/settings/screens/settings_screen.dart';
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

    final loaded =
        userAsync.hasValue && donationsAsync.hasValue && daysLeftAsync.hasValue;
    final offer = ref.watch(homeOfferProvider).value;
    final requiresAgeConfirmation = (user?.age ?? 0) >= 65;

    Future<void> addDonation() async {
      if (daysLeft > 0) {
        final proceed = await showKoloConfirm(
          context,
          title: t.tooEarlyToDonate,
          message: t.tooEarlyBody(
            formatDate(
              context,
              CalculationService.availableOn(
                ref.read(currentDateProvider),
                daysLeft,
              ),
            ),
          ),
          confirmLabel: t.addAnyway,
        );
        if (!proceed || !context.mounted) return;
      }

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
            icon: const Icon(Icons.library_books_rounded),
            tooltip: t.recommendationsTitle,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RecommendationsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person_rounded),
            tooltip: t.profileTitle,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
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
          if (!loaded)
            const KoloSkeleton(
              width: double.infinity,
              height: 360,
              borderRadius: KoloRadius.container,
            )
          else ...[
            DonationCountdown(
              daysLeft: daysLeft,
              donations: donations,
              user: user,
            ),
            if (offer != null) ...[
              const SizedBox(height: KoloSpace.md),
              HomeOfferCard(offer: offer),
            ],
            if (daysLeft <= 3) ...[
              const SizedBox(height: KoloSpace.md),
              const PrepareCard(),
            ],
            if (donations.isNotEmpty) ...[
              const SizedBox(height: KoloSpace.lg),
              LastDonationCard(donation: donations.first),
            ],
            if (requiresAgeConfirmation) ...[
              const SizedBox(height: KoloSpace.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: KoloSpace.sm),
                  Expanded(
                    child: Text(
                      t.ageLimitBanner,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
      bottomNavigationBar: KoloBottomAction(
        label: t.addDonation,
        icon: Icons.add_rounded,
        onPressed: loaded ? addDonation : null,
      ),
    );
  }
}
