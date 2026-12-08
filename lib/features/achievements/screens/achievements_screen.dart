import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/features/achievements/providers/achievements_provider.dart';
import 'package:bloody/features/achievements/widgets/achievement_tile.dart';
import 'package:bloody/l10n/app_localizations.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final achievementsAsync = ref.watch(achievementsProvider(localeCode));

    return Scaffold(
      appBar: KoloAppBar(title: t.achievementsTitle),
      body: achievementsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => KoloErrorState(
          onRetry: () => ref.invalidate(achievementsProvider(localeCode)),
        ),
        data: (achievements) => SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: achievements.entries.map((entry) {
              final category = entry.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns =
                          MediaQuery.textScalerOf(context).scale(1) > 1.3
                          ? 2
                          : 3;
                      const spacing = 16.0;
                      final tileWidth =
                          (constraints.maxWidth - spacing * (columns - 1)) /
                          columns;
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: category.achievements
                            .map<Widget>(
                              (a) => SizedBox(
                                width: tileWidth,
                                child: AchievementTile(
                                  icon: a.icon ?? category.icon,
                                  title: a.title,
                                  subtitle: a.level?.toString() ?? "",
                                  description: a.description ?? "",
                                  achieved: a.achieved,
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
