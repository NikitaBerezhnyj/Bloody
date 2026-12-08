import 'package:flutter/material.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/core/widgets/status_screen.dart';

class ChangesSavedScreen extends StatelessWidget {
  const ChangesSavedScreen({super.key});

  void _onBackToDetails(BuildContext context) {
    Navigator.of(context)
      ..pop()
      ..pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return StatusScreen(
      icon: Icons.check_rounded,
      title: t.changesSavedTitle,
      body: t.changesSavedBody,
      actionLabel: t.backToDetails,
      onAction: () => _onBackToDetails(context),
    );
  }
}
