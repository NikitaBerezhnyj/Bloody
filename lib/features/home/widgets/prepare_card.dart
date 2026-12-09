import 'package:bloody/features/recommendations/screens/recommendations_screen.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';

class PrepareCard extends StatelessWidget {
  const PrepareCard({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: const KoloMark(Icons.library_books_rounded, size: 40),
        title: Text(t.homePrepareTitle),
        subtitle: Text(t.homePrepareHint),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RecommendationsScreen()),
        ),
      ),
    );
  }
}
