import 'package:flutter/material.dart';
import 'package:kiosk_data/kiosk_data.dart';

/// Register a participant ID for a client (admin or physician dashboard).
Future<void> showRegisterParticipantDialog(
  BuildContext context, {
  required String clientId,
}) async {
  final idController = TextEditingController();
  final repo = ParticipantRepository();

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Register participant'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'IDs must be registered here before use on the Android kiosk. '
            'Typos on the tablet will not create new participants.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: idController,
            decoration: const InputDecoration(
              labelText: 'Participant ID',
              hintText: 'e.g. P-001',
            ),
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Register'),
        ),
      ],
    ),
  );

  if (ok != true || idController.text.trim().isEmpty) return;

  try {
    await repo.createParticipant(
      participantId: idController.text.trim(),
      clientId: clientId,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registered ${idController.text.trim()}')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    }
  }
}
