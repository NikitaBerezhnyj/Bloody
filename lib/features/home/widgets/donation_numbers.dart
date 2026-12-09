import 'package:bloody/features/donations/domain/calculation_service.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/profile/domain/user.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

class DonationNumbers extends StatelessWidget {
  final List<Donation> donations;
  final User? user;
  final DateTime today;

  const DonationNumbers({
    super.key,
    required this.donations,
    required this.user,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final total = donations.length;
    final inYear = CalculationService.wholeBloodInLastYear(
      donations,
      today,
    ).length;
    final limit = CalculationService.wholeBloodLimit(user);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KoloSpace.sm,
        vertical: KoloSpace.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _Number(
              value: '$total',
              label: t.statsTotalDonations(total),
            ),
          ),
          Expanded(
            child: Semantics(
              label: t.homeYearLimitSemantics(inYear, limit),
              excludeSemantics: true,
              child: _Number(value: '$inYear/$limit', label: t.homeYearLimit),
            ),
          ),
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  final String value;
  final String label;

  const _Number({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: KoloSpace.xs),
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontFeatures: koloTabularFigures,
            ),
          ),
          const SizedBox(height: KoloSpace.xs),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
