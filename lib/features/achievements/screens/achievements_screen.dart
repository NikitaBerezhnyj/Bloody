import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/features/achievements/providers/achievements_provider.dart';
import 'package:bloody/features/achievements/widgets/achievement_ui.dart';
import 'package:bloody/l10n/app_localizations.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: KoloAppBar(title: t.achievementsTitle),
      body: KoloAsyncView(
        value: ref.watch(achievementsProvider),
        loading: const KoloListSkeleton(),
        onRetry: () => ref.invalidate(achievementsProvider),
        data: (categories) => SafeArea(
          top: false,
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
              vertical: KoloSpace.md,
            ),
            children: [
              for (final MapEntry(:key, :value) in categories.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: KoloSpace.md),
                  child: KoloAchievementSection(
                    title: achievementCategoryName(t, key),
                    achievements: [for (final a in value) a.card(t)],
                    onShare: (a) => shareAchievement(context, a),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
