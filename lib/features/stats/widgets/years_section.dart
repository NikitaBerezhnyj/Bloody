import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/donations/widgets/donation_labels.dart';
import 'package:bloody/core/widgets/detail_row.dart';

class YearsSection extends StatefulWidget {
  final List<Donation> donations;
  final AppLocalizations t;

  const YearsSection({super.key, required this.donations, required this.t});

  @override
  State<YearsSection> createState() => _YearsSectionState();
}

class _YearsSectionState extends State<YearsSection> {
  int? _selectedYear;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final years = widget.donations.map((d) => d.date.year).toSet().toList()
      ..sort();
    final year = years.contains(_selectedYear) ? _selectedYear! : years.last;
    final idx = years.indexOf(year);

    final yearDonations = widget.donations
        .where((d) => d.date.year == year)
        .toList();
    final types = ['donationWholeBlood', 'donationPlasma', 'donationPlatelets']
        .map((key) => (key, yearDonations.where((d) => d.type == key).length))
        .where((e) => e.$2 > 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KoloSection(
          title: t.statsPerYear,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                KoloSpace.md,
                KoloSpace.xs,
                KoloSpace.sm,
                KoloSpace.xs,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 20,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: KoloSpace.md),
                  Expanded(
                    child: Text('$year', style: theme.textTheme.titleMedium),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded),
                    tooltip: t.previousYear,
                    onPressed: idx > 0
                        ? () => setState(() => _selectedYear = years[idx - 1])
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded),
                    tooltip: t.nextYear,
                    onPressed: idx < years.length - 1
                        ? () => setState(() => _selectedYear = years[idx + 1])
                        : null,
                  ),
                ],
              ),
            ),
            for (final (key, count) in types)
              DetailRow(
                icon: typeIcon(key),
                label: typeLabel(t, key),
                value: '$count',
              ),
          ],
        ),
      ],
    );
  }
}
