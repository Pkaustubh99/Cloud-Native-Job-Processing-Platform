import 'package:flutter/material.dart';
import 'package:kiosk_data/kiosk_data.dart';

/// Registration happens on the Android kiosk. This dialog is kept for reference.
Future<void> showRegisterParticipantDialog(
  BuildContext context, {
  required String clientId,
}) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Register participant'),
      content: const Text(
        'Participants register on the Android kiosk after consent.\n\n'
        'Enter their phone number on the tablet to begin registration.',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
