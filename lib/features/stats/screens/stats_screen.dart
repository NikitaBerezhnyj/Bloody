import 'package:kolo_app/kolo_app.dart';
import 'package:bloody/features/stats/widgets/summary_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/stats/domain/donation_stats.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/stats/widgets/details_section.dart';
import 'package:bloody/features/stats/widgets/years_section.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final donationsAsync = ref.watch(donationsProvider);

    return Scaffold(
      appBar: KoloAppBar(title: t.statsTitle),
      body: donationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            KoloErrorState(onRetry: () => ref.invalidate(donationsProvider)),
        data: (donations) {
          if (donations.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const KoloMark(Icons.favorite_rounded),
                  const SizedBox(height: KoloSpace.lg),
                  Text(t.noDonations, textAlign: TextAlign.center),
                ],
              ),
            );
          }

          final stats = DonationStats.from(donations);

          return SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                SummarySection(stats: stats, t: t),
                const SizedBox(height: 24),
                YearsSection(donations: donations, t: t),
                const SizedBox(height: 24),
                DetailsSection(stats: stats, t: t),
              ],
            ),
          );
        },
      ),
    );
  }
}
