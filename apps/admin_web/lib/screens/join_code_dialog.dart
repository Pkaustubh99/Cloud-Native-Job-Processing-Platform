import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shows a clinic's join code for the admin to pass to its therapists.
///
/// The code is what binds a self-registering therapist to this clinic, so it
/// should go to the therapist directly rather than into a shared channel.
Future<void> showJoinCodeDialog(
  BuildContext context, {
  required String clinicName,
  required String joinCode,
  bool isNewClinic = true,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(isNewClinic ? 'Clinic created' : 'Clinic join code'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Therapists at $clinicName register with this code:'),
          const SizedBox(height: 16),
          SelectableText(
            joinCode,
            style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                  fontFamily: 'monospace',
                  letterSpacing: 2,
                ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Anyone holding this code can create an account that reads this '
            'clinic\'s patient data. Send it to each therapist directly, and '
            'regenerate it if it is shared more widely.',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: joinCode));
            messenger.showSnackBar(
              const SnackBar(content: Text('Join code copied')),
            );
          },
          child: const Text('Copy'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Done'),
        ),
      ],
    ),
  );
}
