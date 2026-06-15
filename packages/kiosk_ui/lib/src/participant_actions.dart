import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

Future<void> showEditParticipantNameDialog(
  BuildContext context, {
  required Participant participant,
  required String clientId,
}) async {
  final controller = TextEditingController(text: participant.displayName);
  final repo = ParticipantRepository();

  final saved = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Edit name — ${participant.id}'),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(
          labelText: 'Display name',
          hintText: 'Optional friendly name',
        ),
        autofocus: true,
        textCapitalization: TextCapitalization.words,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Save'),
        ),
      ],
    ),
  );

  if (saved != true || !context.mounted) return;

  try {
    await repo.updateDisplayName(
      participantId: participant.id,
      clientId: clientId,
      displayName: controller.text,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Participant name updated')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_participantErrorMessage(e)),
        ),
      );
    }
  }
}

String _participantErrorMessage(Object error) {
  final message = error.toString();
  if (message.contains('permission-denied') ||
      message.contains('PERMISSION_DENIED')) {
    return 'Permission denied. Ask your admin to deploy the latest '
        'Firestore rules (firebase deploy --only firestore:rules).';
  }
  return message;
}

Future<bool> showDeleteParticipantConfirmation(
  BuildContext context, {
  required Participant participant,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete participant?'),
      content: Text(
        'Delete ${participant.label} (${participant.id})?\n\n'
        'This removes the participant from your list. '
        'Past session data is kept.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed == true;
}

Future<void> deleteParticipantWithConfirmation(
  BuildContext context, {
  required Participant participant,
  required String clientId,
  VoidCallback? onDeleted,
}) async {
  final confirmed = await showDeleteParticipantConfirmation(
    context,
    participant: participant,
  );
  if (!confirmed || !context.mounted) return;

  final repo = ParticipantRepository();
  try {
    await repo.deleteParticipant(
      participantId: participant.id,
      clientId: clientId,
    );
    onDeleted?.call();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted ${participant.id}')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_participantErrorMessage(e)),
        ),
      );
    }
  }
}
