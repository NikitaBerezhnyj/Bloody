import 'package:bloody/core/time/time_service_provider.dart';
import 'package:bloody/core/utils/format.dart';
import 'package:bloody/features/donations/domain/calculation_service.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/home/widgets/donation_numbers.dart';
import 'package:bloody/features/profile/domain/user.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kolo_app/kolo_app.dart';

class DonationCountdown extends ConsumerWidget {
  final int daysLeft;
  final List<Donation> donations;
  final User? user;

  const DonationCountdown({
    super.key,
    required this.daysLeft,
    required this.donations,
    required this.user,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final today = ref.watch(currentDateProvider);
    final availableOn = CalculationService.availableOn(today, daysLeft);

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          Semantics(
            container: true,
            label: daysLeft == 0
                ? t.canDonate
                : '$daysLeft ${t.homeDaysLabel(daysLeft)}. '
                      '${t.homeAvailableFrom(formatDate(context, availableOn))}',
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KoloSpace.lg,
                vertical: KoloSpace.xl,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    if (daysLeft == 0) ...[
                      const KoloMark(
                        Icons.check_rounded,
                        size: 72,
                        filled: true,
                      ),
                      const SizedBox(height: KoloSpace.md),
                      Text(
                        t.canDonate,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ] else ...[
                      Text(
                        '$daysLeft',
                        style: theme.textTheme.displayLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontFeatures: koloTabularFigures,
                        ),
                      ),
                      Text(
                        t.homeDaysLabel(daysLeft),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: KoloSpace.sm),
                      Text(
                        t.homeAvailableFrom(formatDate(context, availableOn)),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (donations.isNotEmpty && user != null) ...[
            const Divider(indent: KoloSpace.md, endIndent: KoloSpace.md),
            DonationNumbers(donations: donations, user: user!, today: today),
          ],
        ],
      ),
    );
  }
}
