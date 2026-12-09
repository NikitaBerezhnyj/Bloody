import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/stats/domain/donation_stats.dart';
import 'package:bloody/features/donations/widgets/donation_labels.dart';

class SummarySection extends StatelessWidget {
  final DonationStats stats;
  final AppLocalizations t;

  const SummarySection({super.key, required this.stats, required this.t});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final types = [
      ('donationWholeBlood', stats.wholeBlood),
      ('donationPlasma', stats.plasma),
      ('donationPlatelets', stats.platelets),
    ].where((e) => e.$2 > 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${stats.total}',
          style: theme.textTheme.displayMedium?.copyWith(color: scheme.primary),
        ),
        Text(
          t.statsTotalDonations(stats.total),
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: KoloSpace.lg),
        KoloSection(
          children: [
            for (final (key, count) in types)
              _TypeRow(
                icon: typeIcon(key),
                label: typeLabel(t, key),
                count: count,
                share: count / stats.total,
              ),
          ],
        ),
      ],
    );
  }
}

class _TypeRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final double share;

  const _TypeRow({
    required this.icon,
    required this.label,
    required this.count,
    required this.share,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KoloSpace.md,
        vertical: KoloSpace.md,
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.primary, size: 20),
          const SizedBox(width: KoloSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: KoloSpace.sm),
                ClipRRect(
                  borderRadius: KoloRadius.mark,
                  child: LinearProgressIndicator(value: share, minHeight: 6),
                ),
              ],
            ),
          ),
          const SizedBox(width: KoloSpace.md),
          SizedBox(
            width: 36,
            child: Text(
              '$count',
              textAlign: TextAlign.end,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}
