import 'package:flutter/material.dart';
import 'package:bloody/l10n/app_localizations.dart';

class DonationPermissionDialog extends StatelessWidget {
  const DonationPermissionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      icon: Icon(Icons.health_and_safety_rounded, color: colorScheme.error),
      title: Text(t.permissionDialogTitle, textAlign: TextAlign.center),
      content: Text(t.permissionDialogDescription, textAlign: TextAlign.center),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(t.no),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(t.yes),
        ),
      ],
    );
  }
}
