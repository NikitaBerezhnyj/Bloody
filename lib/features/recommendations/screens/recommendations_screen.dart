import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:bloody/l10n/app_localizations.dart';

class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    final List<({String title, List<String> items, IconData icon})>
    recommendations = [
      (
        title: t.recBeforeDonation,
        icon: Icons.water_drop_rounded,
        items: [
          t.recBeforeDonation1,
          t.recBeforeDonation2,
          t.recBeforeDonation3,
          t.recBeforeDonation4,
          t.recBeforeDonation5,
          t.recBeforeDonation6,
        ],
      ),
      (
        title: t.recAfterDonation,
        icon: Icons.healing_rounded,
        items: [
          t.recAfterDonation1,
          t.recAfterDonation2,
          t.recAfterDonation3,
          t.recAfterDonation4,
          t.recAfterDonation5,
        ],
      ),
      (
        title: t.recNutrition,
        icon: Icons.restaurant_rounded,
        items: [
          t.recNutrition1,
          t.recNutrition2,
          t.recNutrition3,
          t.recNutrition4,
          t.recNutrition5,
        ],
      ),
      (
        title: t.recRestrictions,
        icon: Icons.block_rounded,
        items: [
          t.recRestrictions1,
          t.recRestrictions2,
          t.recRestrictions3,
          t.recRestrictions4,
          t.recRestrictions5,
          t.recRestrictions6,
        ],
      ),
    ];

    return Scaffold(
      appBar: KoloAppBar(title: t.recommendationsTitle),
      body: SafeArea(
        top: false,
        child: ListView.separated(
          padding: EdgeInsets.fromLTRB(
            koloSidePadding(MediaQuery.sizeOf(context).width),
            16,
            koloSidePadding(MediaQuery.sizeOf(context).width),
            32,
          ),
          itemCount: recommendations.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final section = recommendations[index];
            return _RecommendationCard(section: section);
          },
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final ({String title, List<String> items, IconData icon}) section;

  const _RecommendationCard({required this.section});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: KoloRadius.inner,
                  ),
                  child: Icon(
                    section.icon,
                    color: colorScheme.onPrimaryContainer,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    section.title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...section.items.map(
              (advice) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(advice, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
