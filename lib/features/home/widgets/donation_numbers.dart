import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/stats/domain/donation_stats.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

class DonationNumbers extends StatelessWidget {
  final List<Donation> donations;

  const DonationNumbers({super.key, required this.donations});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final stats = DonationStats.from(donations);
    final thisYear = donations
        .where((d) => d.date.year == DateTime.now().year)
        .length;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (value, label)) in [
            (stats.total, t.statsTotalDonations(stats.total)),
            (thisYear, t.homeThisYear),
            (stats.daysSinceLast, t.homeSinceLast(stats.daysSinceLast)),
          ].indexed) ...[
            if (i > 0) const SizedBox(width: KoloSpace.sm),
            Expanded(
              child: _Number(value: value, label: label),
            ),
          ],
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  final int value;
  final String label;

  const _Number({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(KoloSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$value',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontFeatures: koloTabularFigures,
              ),
            ),
            const SizedBox(height: KoloSpace.xs),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
