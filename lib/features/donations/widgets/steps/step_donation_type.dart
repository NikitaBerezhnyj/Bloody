import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:bloody/core/constants/app_constants.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/donations/widgets/donation_labels.dart';
import 'package:bloody/features/donations/widgets/selection_card.dart';
import 'package:bloody/features/donations/widgets/step_wrapper.dart';

class StepDonationType extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onChanged;

  const StepDonationType({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return StepWrapper(
      title: t.donationType,
      child: Column(
        children: donationTypes.map((key) {
          final isSelected = selected == key;
          return Padding(
            padding: const EdgeInsets.only(bottom: KoloSpace.md),
            child: SelectionCard(
              icon: typeIcon(key),
              label: typeLabel(t, key),
              isSelected: isSelected,
              onTap: () => onChanged(key),
            ),
          );
        }).toList(),
      ),
    );
  }
}
