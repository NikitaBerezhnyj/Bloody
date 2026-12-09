import 'package:kolo_app/kolo_app.dart';
import 'package:flutter/material.dart';
import 'package:bloody/core/constants/app_constants.dart';
import 'package:bloody/features/profile/domain/user.dart';
import 'package:bloody/l10n/app_localizations.dart';
import 'package:bloody/features/profile/domain/profile_validator.dart';
import 'package:bloody/core/utils/format.dart';

class ProfileForm extends StatefulWidget {
  final User? initialUser;
  final Future<void> Function(User updatedUser) onSave;

  const ProfileForm({super.key, this.initialUser, required this.onSave});

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  DateTime? _birthday;
  String? _genderKey;
  String? _bloodType;
  bool _autoValidate = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    if (widget.initialUser != null) _initFromUser(widget.initialUser!);
  }

  void _initFromUser(User user) {
    if (_initialized) return;
    _nameController.text = user.name;
    _birthday = user.birthday;
    _genderKey = user.gender;
    _bloodType = user.bloodType;
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthday(BuildContext context, AppLocalizations t) async {
    final now = DateTime.now();
    final initialDate =
        _birthday ?? DateTime(now.year - 18, now.month, now.day);
    final firstDate = DateTime(now.year - 100, now.month, now.day);
    final lastDate = now;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) {
      setState(() => _birthday = picked);
      if (_autoValidate) _formKey.currentState?.validate();
    }
  }

  void _save(AppLocalizations t) {
    setState(() {
      _autoValidate = true;
    });

    if (!_formKey.currentState!.validate() ||
        _birthday == null ||
        _genderKey == null ||
        _bloodType == null) {
      return;
    }

    final user = User(
      id: widget.initialUser?.id,
      name: _nameController.text.trim(),
      birthday: _birthday!,
      gender: _genderKey!,
      bloodType: _bloodType!,
    );
    widget.onSave(user);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final genderMap = {"male": t.male, "female": t.female};

    final formFields = <Widget>[
      TextFormField(
        controller: _nameController,
        decoration: InputDecoration(labelText: t.nameLabel),
        validator: (v) => validateName(v, t.nameError),
        onChanged: (_) {
          if (_autoValidate) _formKey.currentState?.validate();
        },
      ),
      const SizedBox(height: KoloSpace.md),
      GestureDetector(
        onTap: () => _pickBirthday(context, t),
        child: AbsorbPointer(
          child: TextFormField(
            controller: TextEditingController(
              text: _birthday != null ? formatDate(context, _birthday!) : '',
            ),
            decoration: InputDecoration(
              labelText: t.birthdayLabel,
              hintText: t.birthdayError,
            ),
            validator: (_) => validateBirthday(
              _birthday,
              t.birthdayError,
              t.birthdayValidation,
            ),
          ),
        ),
      ),
      const SizedBox(height: KoloSpace.md),
      DropdownButtonFormField<String>(
        initialValue: _genderKey,
        decoration: InputDecoration(labelText: t.genderLabel),
        items: genderMap.entries
            .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
            .toList(),
        onChanged: (val) => setState(() => _genderKey = val),
        validator: (v) => validateRequired(v, t.genderError),
      ),
      const SizedBox(height: KoloSpace.md),
      DropdownButtonFormField<String>(
        initialValue: _bloodType,
        decoration: InputDecoration(labelText: t.bloodTypeLabel),
        items: bloodTypes
            .map(
              (bt) =>
                  DropdownMenuItem(value: bt, child: Text(bloodTypeLabel(bt))),
            )
            .toList(),
        onChanged: (val) => setState(() => _bloodType = val),
        validator: (v) => validateRequired(v, t.bloodTypeError),
      ),
    ];

    return Column(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal:
                    KoloSpace.lg + koloGutter(MediaQuery.sizeOf(context).width),
              ),
              child: Form(
                key: _formKey,
                autovalidateMode: _autoValidate
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: formFields,
                ),
              ),
            ),
          ),
        ),
        KoloBottomAction(label: t.save, onPressed: () => _save(t)),
      ],
    );
  }
}
