import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/donations/widgets/donation_labels.dart';
import 'package:bloody/features/donations/widgets/selection_card.dart';
import 'package:bloody/features/donations/widgets/step_wrapper.dart';

class StepFeeling extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onChanged;

  const StepFeeling({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return StepWrapper(
      title: t.feeling,
      child: Column(
        children: getFeelings(t).map((f) {
          final isSelected = selected == f.key;
          return Padding(
            padding: const EdgeInsets.only(bottom: KoloSpace.md),
            child: SelectionCard(
              icon: f.icon,
              label: f.label,
              isSelected: isSelected,
              onTap: () => onChanged(f.key),
            ),
          );
        }).toList(),
      ),
    );
  }
}
