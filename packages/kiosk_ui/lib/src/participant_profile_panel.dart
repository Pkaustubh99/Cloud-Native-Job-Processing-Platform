import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kiosk_core/kiosk_core.dart';

String genderLabel(String gender) {
  switch (gender) {
    case 'male':
      return 'Male';
    case 'female':
      return 'Female';
    case 'other':
      return 'Other';
    case 'prefer_not_to_say':
      return 'Prefer not to say';
    default:
      return gender.isEmpty ? '—' : gender;
  }
}

String consentStatusLabel(ConsentRecord consent) {
  if (!consent.isRecorded) return 'Not recorded';
  if (consent.optedOutAt != null) return 'Opted out';
  return consent.accepted ? 'Accepted' : 'Declined';
}

class ParticipantProfilePanel extends StatelessWidget {
  const ParticipantProfilePanel({
    super.key,
    required this.participant,
    required this.onOptOutResearch,
    required this.onResetPassword,
    this.busy = false,
  });

  final Participant participant;
  final Future<void> Function() onOptOutResearch;
  final Future<void> Function() onResetPassword;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            participant.label,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Phone: ${participant.id}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          _infoRow(context, 'Name', participant.name.isEmpty ? '—' : participant.name),
          _infoRow(
            context,
            'Age',
            participant.age?.toString() ?? '—',
          ),
          _infoRow(context, 'Gender', genderLabel(participant.gender)),
          _infoRow(
            context,
            'Registered',
            participant.isRegistered ? 'Yes' : 'No',
          ),
          if (participant.isRegistered) ...[
            const Divider(height: 32),
            Text(
              'MindCheck login',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _loginPhoneRow(context, participant.id),
            const SizedBox(height: 6),
            Text(
              'Patients sign in with this phone number. On first MindCheck '
              'login they must choose a new password. Use "Reset password to '
              'phone" if they cannot sign in — they will be asked to reset '
              'again on the next login.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const Divider(height: 32),
          Text(
            'Consent',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _infoRow(
            context,
            'General',
            consentStatusLabel(participant.generalConsent),
          ),
          _infoRow(
            context,
            'Research',
            consentStatusLabel(participant.researchConsent),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (participant.hasResearchConsent)
                OutlinedButton.icon(
                  onPressed: busy ? null : onOptOutResearch,
                  icon: const Icon(Icons.science_outlined),
                  label: const Text('Opt out of research'),
                ),
              if (participant.isRegistered)
                OutlinedButton.icon(
                  onPressed: busy ? null : onResetPassword,
                  icon: const Icon(Icons.lock_reset),
                  label: const Text('Reset password to phone'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _loginPhoneRow(BuildContext context, String phone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              'Phone',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: SelectableText(
              phone,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Copy Phone',
            icon: const Icon(Icons.copy, size: 18),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: phone));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Phone copied')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
