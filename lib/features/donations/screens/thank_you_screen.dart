import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/profile/providers/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/achievements/domain/achievement_service.dart';
import 'package:bloody/features/home_widget/providers/widget_prompt_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/core/widgets/status_screen.dart';
import 'package:bloody/features/achievements/screens/achievement_unlock_screen.dart';
import 'package:bloody/features/home/providers/navigation_provider.dart';

class ThankYouScreen extends ConsumerWidget {
  final int? newDonationId;

  const ThankYouScreen({super.key, this.newDonationId});

  Future<void> _onGoToJournal(BuildContext context, WidgetRef ref) async {
    final prompt = ref.read(widgetPromptProvider);
    final donations = ref.read(donationsProvider.future);
    final user = ref.read(userProvider.future);
    final newlyUnlocked = AchievementService.newlyUnlocked(
      await donations,
      await user,
      newDonationId,
    );

    if (!context.mounted) return;

    var viewAll = false;
    if (newlyUnlocked.isNotEmpty) {
      final route = achievementUnlockRoute(newlyUnlocked);
      viewAll = await Navigator.push(context, route) ?? false;

      if (!context.mounted) return;
    }

    await prompt.markHasDonation();

    if (!context.mounted) return;

    ref
        .read(appTabProvider.notifier)
        .select(viewAll ? AppTab.progress : AppTab.journal);
    if (viewAll) {
      ref.read(progressViewProvider.notifier).select(ProgressView.achievements);
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    return StatusScreen(
      icon: Icons.favorite_rounded,
      title: t.thankYouTitle,
      body: t.thankYouBody,
      actionLabel: t.goToJournal,
      onAction: () => _onGoToJournal(context, ref),
    );
  }
}
