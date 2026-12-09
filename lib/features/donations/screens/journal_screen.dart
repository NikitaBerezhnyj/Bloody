import 'package:kolo_app/kolo_app.dart';
import 'package:bloody/core/utils/format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/donations/widgets/donation_labels.dart';
import 'package:bloody/features/donations/screens/donation_detail_screen.dart';

class JournalScreen extends ConsumerWidget {
  const JournalScreen({super.key});

  Future<bool> _confirmDelete(BuildContext context, AppLocalizations t) =>
      showKoloConfirm(
        context,
        title: t.deleteDonation,
        message: t.deleteDonationContent,
        confirmLabel: KoloLocalizations.of(context).delete,
        destructive: true,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final donationsAsync = ref.watch(donationsProvider);
    final side = koloSidePadding(MediaQuery.sizeOf(context).width);

    return Scaffold(
      appBar: KoloAppBar(title: t.journalTitle),
      body: KoloAsyncView(
        value: donationsAsync,
        loading: const KoloListSkeleton(),
        onRetry: () => ref.invalidate(donationsProvider),
        data: (donations) {
          if (donations.isEmpty) {
            return KoloEmptyState(
              icon: Icons.book_rounded,
              title: t.noDonations,
            );
          }

          return ListView(
            padding: EdgeInsets.symmetric(
              horizontal: side,
              vertical: KoloSpace.md,
            ),
            children: [
              for (final year in {for (final d in donations) d.date.year}) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    KoloSpace.xs,
                    KoloSpace.sm,
                    KoloSpace.xs,
                    KoloSpace.sm,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(
                      '$year',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                for (final d in donations.where((d) => d.date.year == year))
                  Padding(
                    padding: const EdgeInsets.only(bottom: KoloSpace.sm),
                    child: _DonationTile(
                      donation: d,
                      confirmDelete: () => _confirmDelete(context, t),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DonationTile extends ConsumerWidget {
  final Donation donation;
  final Future<bool> Function() confirmDelete;

  const _DonationTile({required this.donation, required this.confirmDelete});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final d = donation;
    final details = [
      formatDate(context, d.date),
      formatTime(context, d.time),
      if (d.feeling.isNotEmpty) feelingLabel(t, d.feeling),
    ].join(' · ');

    return Dismissible(
      key: ValueKey(d.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirmDelete(),
      onDismissed: (_) {
        ref.read(donationsProvider.notifier).delete(d.id!);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(t.donationDeleted)));
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: KoloSpace.lg),
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: KoloRadius.container,
        ),
        child: Icon(Icons.delete_rounded, color: scheme.onError),
      ),
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DonationDetailScreen(donationId: d.id!),
            ),
          ),
          leading: KoloMark(typeIcon(d.type), size: 40),
          title: Text(typeLabel(t, d.type)),
          subtitle: Text(
            d.notes.isEmpty ? details : '$details\n${d.notes}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
        ),
      ),
    );
  }
}
