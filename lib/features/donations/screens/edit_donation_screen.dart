import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/donations/domain/donation.dart';
import 'package:bloody/features/donations/providers/donations_provider.dart';
import 'package:bloody/core/widgets/button.dart';
import 'package:bloody/features/donations/widgets/steps/step_date_time.dart';
import 'package:bloody/features/donations/widgets/steps/step_donation_type.dart';
import 'package:bloody/features/donations/widgets/steps/step_feeling.dart';
import 'package:bloody/features/donations/widgets/steps/step_notes.dart';
import 'package:bloody/features/donations/widgets/steps/step_confirmation.dart';
import 'package:bloody/features/donations/screens/changes_saved_screen.dart';

class EditDonationScreen extends ConsumerStatefulWidget {
  final Donation donation;

  const EditDonationScreen({super.key, required this.donation});

  @override
  ConsumerState<EditDonationScreen> createState() => _EditDonationScreenState();
}

class _EditDonationScreenState extends ConsumerState<EditDonationScreen> {
  int? _editingField;

  late DateTime _date;
  late TimeOfDay _time;
  late String _type;
  late String _feeling;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final d = widget.donation;
    _date = d.date;
    _time = d.time;
    _type = d.type;
    _feeling = d.feeling;
    _notesController = TextEditingController(text: d.notes);
    _notesController.addListener(_onNotesChanged);
  }

  void _onNotesChanged() => setState(() {});

  @override
  void dispose() {
    _notesController.removeListener(_onNotesChanged);
    _notesController.dispose();
    super.dispose();
  }

  void _openField(int field) => setState(() => _editingField = field);
  void _backToConfirmation() => setState(() => _editingField = null);

  Future<void> _save() async {
    final updated = Donation(
      id: widget.donation.id,
      date: _date,
      time: _time,
      type: _type,
      feeling: _feeling,
      notes: _notesController.text,
    );

    await ref.read(donationsProvider.notifier).edit(updated);
    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChangesSavedScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final editing = _editingField != null;

    // While a field is open, back returns to the summary, not out of the screen.
    return PopScope(
      canPop: !editing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToConfirmation();
      },
      child: Scaffold(
        appBar: KoloAppBar(
          title: editing ? _fieldTitle(t, _editingField!) : t.editDonation,
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: KeyedSubtree(
            key: ValueKey(_editingField),
            child: _buildBody(t),
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: PrimaryButton(
            label: editing ? t.done : t.save,
            onPressed: editing ? _backToConfirmation : _save,
          ),
        ),
      ),
    );
  }

  String _fieldTitle(AppLocalizations t, int field) {
    switch (field) {
      case 0:
        return t.date;
      case 1:
        return t.donationType;
      case 2:
        return t.feeling;
      case 3:
        return t.notes;
      default:
        return t.editDonation;
    }
  }

  Widget _buildBody(AppLocalizations t) {
    switch (_editingField) {
      case 0:
        return StepDateTime(
          selectedDate: _date,
          selectedTime: _time,
          onDateChanged: (d) => setState(() => _date = d),
          onTimeChanged: (v) => setState(() => _time = v),
        );
      case 1:
        return StepDonationType(
          selected: _type,
          onChanged: (v) => setState(() => _type = v),
        );
      case 2:
        return StepFeeling(
          selected: _feeling,
          onChanged: (v) => setState(() => _feeling = v),
        );
      case 3:
        return StepNotes(controller: _notesController);
      default:
        return StepConfirmation(
          date: _date,
          time: _time,
          typeKey: _type,
          feelingKey: _feeling,
          notes: _notesController.text,
          onEditStep: _openField,
        );
    }
  }
}
