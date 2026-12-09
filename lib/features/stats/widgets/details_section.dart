import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/stats/domain/donation_stats.dart';
import 'package:bloody/core/widgets/detail_row.dart';

class DetailsSection extends StatelessWidget {
  final DonationStats stats;
  final AppLocalizations t;

  const DetailsSection({super.key, required this.stats, required this.t});

  @override
  Widget build(BuildContext context) {
    final items = <({IconData icon, String label, String value})>[
      if (stats.firstDate != null)
        (
          icon: Icons.calendar_today_rounded,
          label: t.statsFirstDonation,
          value: MaterialLocalizations.of(
            context,
          ).formatShortDate(stats.firstDate!),
        ),
      if (stats.lastDate != null)
        (
          icon: Icons.event_available_rounded,
          label: t.statsLastDonation,
          value: MaterialLocalizations.of(
            context,
          ).formatShortDate(stats.lastDate!),
        ),
      if (stats.total > 1)
        (
          icon: Icons.timelapse_rounded,
          label: t.statsAvgInterval,
          value: '${stats.avgIntervalDays} ${t.statsDays}',
        ),
      if (stats.bestYear != null)
        (
          icon: Icons.workspace_premium_rounded,
          label: t.statsBestYear,
          value: '${stats.bestYear} · ${stats.bestYearCount}×',
        ),
    ];

    if (items.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KoloSection(
          title: t.statsDetails,
          children: [
            for (final item in items)
              DetailRow(icon: item.icon, label: item.label, value: item.value),
          ],
        ),
      ],
    );
  }
}
