import 'package:flutter/material.dart';
import 'package:kolo_app/kolo_app.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/core/utils/format.dart';
import 'package:bloody/features/donations/widgets/picker_tile.dart';
import 'package:bloody/features/donations/widgets/step_wrapper.dart';

class StepDateTime extends StatelessWidget {
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<TimeOfDay> onTimeChanged;

  const StepDateTime({
    super.key,
    required this.selectedDate,
    required this.selectedTime,
    required this.onDateChanged,
    required this.onTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return StepWrapper(
      title: t.date,
      child: Column(
        children: [
          PickerTile(
            icon: Icons.calendar_today_rounded,
            label: t.date,
            value: selectedDate != null
                ? formatDate(context, selectedDate!)
                : t.dateError,
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate ?? now,
                firstDate: DateTime(now.year - 100),
                lastDate: now,
              );
              if (picked != null) onDateChanged(picked);
            },
          ),
          const SizedBox(height: KoloSpace.md),
          PickerTile(
            icon: Icons.access_time_rounded,
            label: t.time,
            value: selectedTime != null
                ? formatTime(context, selectedTime!)
                : t.timeError,
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: selectedTime ?? TimeOfDay.now(),
                builder: (context, child) {
                  return MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(alwaysUse24HourFormat: true),
                    child: child!,
                  );
                },
              );
              if (picked != null) onTimeChanged(picked);
            },
          ),
        ],
      ),
    );
  }
}
