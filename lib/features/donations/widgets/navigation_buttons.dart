import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:bloody/l10n/app_localizations.dart';

class NavigationButtons extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSave;
  final String? nextLabel;

  const NavigationButtons({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    this.onNext,
    this.onBack,
    this.onSave,
    this.nextLabel,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final isLast = currentStep == totalSteps - 1;

    return SafeArea(
      minimum: EdgeInsets.symmetric(
        horizontal: koloSidePadding(MediaQuery.sizeOf(context).width),
        vertical: KoloSpace.md,
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: onBack,
                child: Text(t.back),
              ),
            ),
            const SizedBox(width: KoloSpace.sm),
          ],
          Expanded(
            flex: 2,
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: isLast ? onSave : onNext,
              child: Text(isLast ? t.save : (nextLabel ?? t.next)),
            ),
          ),
        ],
      ),
    );
  }
}
