import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kiosk_l10n/gen_l10n/kiosk_localizations.dart';

class RegistrationForm extends StatefulWidget {
  const RegistrationForm({
    super.key,
    required this.l10n,
    required this.phoneDigits,
    required this.onSubmit,
    required this.busy,
  });

  final KioskLocalizations l10n;
  final String phoneDigits;
  final Future<void> Function({
    required String name,
    required int age,
    required String gender,
  }) onSubmit;
  final bool busy;

  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  String _gender = '';

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.registrationTitle,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.passwordInfoPhone(widget.phoneDigits),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: l10n.registrationName,
            border: const OutlineInputBorder(),
          ),
          textCapitalization: TextCapitalization.words,
          enabled: !widget.busy,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _ageController,
          decoration: InputDecoration(
            labelText: l10n.registrationAge,
            border: const OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          enabled: !widget.busy,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _gender.isEmpty ? null : _gender,
          decoration: InputDecoration(
            labelText: l10n.registrationGender,
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem(value: 'male', child: Text(l10n.genderMale)),
            DropdownMenuItem(value: 'female', child: Text(l10n.genderFemale)),
            DropdownMenuItem(value: 'other', child: Text(l10n.genderOther)),
            DropdownMenuItem(
              value: 'prefer_not_to_say',
              child: Text(l10n.genderPreferNotToSay),
            ),
          ],
          onChanged: widget.busy
              ? null
              : (value) => setState(() => _gender = value ?? ''),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: widget.busy ? null : _submit,
          child: widget.busy
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.continueLabel),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final ageText = _ageController.text.trim();
    final age = int.tryParse(ageText);

    if (name.isEmpty || age == null || age < 1 || age > 120 || _gender.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields.')),
      );
      return;
    }

    await widget.onSubmit(name: name, age: age, gender: _gender);
  }
}

class PasswordInfoScreen extends StatelessWidget {
  const PasswordInfoScreen({
    super.key,
    required this.l10n,
    required this.phoneDigits,
    required this.onContinue,
  });

  final KioskLocalizations l10n;
  final String phoneDigits;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.lock_outline,
          size: 64,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.passwordInfoTitle,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.passwordInfoBody,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Text(
          l10n.passwordInfoPhone(phoneDigits),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Text(
          l10n.passwordInfoReminder,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: onContinue,
          child: Text(l10n.continueLabel),
        ),
      ],
    );
  }
}

class SessionNoteForm extends StatefulWidget {
  const SessionNoteForm({
    super.key,
    required this.l10n,
    required this.onSubmit,
    required this.busy,
  });

  final KioskLocalizations l10n;
  final Future<void> Function(String note) onSubmit;
  final bool busy;

  @override
  State<SessionNoteForm> createState() => _SessionNoteFormState();
}

class _SessionNoteFormState extends State<SessionNoteForm> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.sessionNoteTitle,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'For clinician use before starting the assessment.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _noteController,
          decoration: InputDecoration(
            hintText: l10n.sessionNoteHint,
            border: const OutlineInputBorder(),
          ),
          maxLines: 5,
          enabled: !widget.busy,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: widget.busy
              ? null
              : () => widget.onSubmit(_noteController.text),
          child: widget.busy
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.sessionNoteSaveAndStart),
        ),
      ],
    );
  }
}
