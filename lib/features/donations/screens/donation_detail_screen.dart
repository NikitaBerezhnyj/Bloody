import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/core/utils/date_formatters.dart';
import 'package:bloody/features/donations/widgets/donation_labels.dart';
import 'package:bloody/core/widgets/detail_row.dart';
import 'package:bloody/features/donations/screens/edit_donation_screen.dart';

class DonationDetailScreen extends ConsumerWidget {
  final int donationId;

  const DonationDetailScreen({super.key, required this.donationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final donations = ref.watch(donationsProvider).value ?? [];
    final donation = donations.where((d) => d.id == donationId).firstOrNull;

    if (donation == null) return const SizedBox.shrink();

    final d = donation;

    final dateStr = formatDate(d.date);
    final timeStr = formatTime(d.time);

    return Scaffold(
      appBar: KoloAppBar(
        title: t.detailsView,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EditDonationScreen(donation: donation),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      typeIcon(d.type),
                      color: colorScheme.primary,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(typeLabel(t, d.type), style: textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    '$dateStr  •  $timeStr',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            KoloSection(
              children: [
                DetailRow(
                  icon: Icons.calendar_today_rounded,
                  label: t.date,
                  value: dateStr,
                ),
                DetailRow(
                  icon: Icons.access_time_rounded,
                  label: t.time,
                  value: timeStr,
                ),
                DetailRow(
                  icon: typeIcon(d.type),
                  label: t.donationType,
                  value: typeLabel(t, d.type),
                ),
                DetailRow(
                  icon: feelingIcon(d.feeling),
                  label: t.feeling,
                  value: feelingLabel(t, d.feeling),
                ),
                if (d.notes.isNotEmpty)
                  DetailRow(
                    icon: Icons.notes_rounded,
                    label: t.notes,
                    value: d.notes,
                  ),
              ],
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.symmetric(
          horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
          vertical: KoloSpace.md,
        ),
        child: OutlinedButton(
          onPressed: () => _confirmAndDelete(context, ref),
          child: Text(t.deleteDonation),
        ),
      ),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context)!;
    final confirm = await showKoloConfirm(
      context,
      title: t.deleteDonationTitle,
      message: t.deleteDonationContent,
      confirmLabel: KoloLocalizations.of(context).delete,
      destructive: true,
    );

    if (!confirm || !context.mounted) return;

    await ref.read(donationsProvider.notifier).delete(donationId);

    if (!context.mounted) return;

    Navigator.pop(context);
  }
}
