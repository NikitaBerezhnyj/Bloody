import 'package:kolo_app/kolo_app.dart';
import 'package:bloody/core/utils/date_formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/features/donations/widgets/donation_labels.dart';
import 'package:bloody/features/donations/screens/donation_detail_screen.dart';
import 'package:bloody/features/donations/screens/edit_donation_screen.dart';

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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final donationsAsync = ref.watch(donationsProvider);

    return Scaffold(
      appBar: KoloAppBar(title: t.journalTitle),
      body: donationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            KoloErrorState(onRetry: () => ref.invalidate(donationsProvider)),
        data: (donations) => donations.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const KoloMark(Icons.book_rounded),
                    const SizedBox(height: KoloSpace.lg),
                    Text(t.noDonations, textAlign: TextAlign.center),
                  ],
                ),
              )
            : ListView.builder(
                itemCount: donations.length,
                itemBuilder: (context, i) {
                  final d = donations[i];
                  return Dismissible(
                    key: ValueKey(d.id),
                    direction: DismissDirection.endToStart,

                    confirmDismiss: (_) => _confirmDelete(context, t),
                    onDismissed: (_) {
                      ref.read(donationsProvider.notifier).delete(d.id!);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(t.donationDeleted)),
                      );
                    },
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: const Icon(
                        Icons.delete,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    child: Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DonationDetailScreen(donationId: d.id!),
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        leading: Icon(
                          typeIcon((d.type)),
                          color: colorScheme.primary,
                          size: 36,
                        ),
                        title: Text(
                          "${typeLabel(t, d.type)} — ${formatDate(d.date)} ${formatTime(d.time)}",
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (d.feeling.isNotEmpty)
                              Text(
                                "${t.feeling}: ${feelingLabel(t, d.feeling)}",
                              ),
                            if (d.notes.isNotEmpty)
                              Text("${t.notes}: ${d.notes}"),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () {
                            // ChangesSavedScreen pops twice and expects the details screen underneath.
                            Navigator.of(context)
                              ..push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      DonationDetailScreen(donationId: d.id!),
                                ),
                              )
                              ..push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      EditDonationScreen(donation: d),
                                ),
                              );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
