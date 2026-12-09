import 'package:bloody/core/utils/format.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/donations/screens/donation_detail_screen.dart';
import 'package:bloody/features/donations/widgets/donation_labels.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

class LastDonationCard extends StatelessWidget {
  final Donation donation;

  const LastDonationCard({super.key, required this.donation});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return KoloSection(
      title: t.lastDonation,
      children: [
        ListTile(
          leading: KoloMark(typeIcon(donation.type), size: 40),
          title: Text(typeLabel(t, donation.type)),
          subtitle: Text(formatDate(context, donation.date)),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DonationDetailScreen(donationId: donation.id!),
            ),
          ),
        ),
      ],
    );
  }
}
