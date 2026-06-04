import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';
import 'package:kiosk_ui/kiosk_ui.dart';

/// Client-scoped participant list (shared by all physicians under this client).
class ParticipantsAdminScreen extends StatelessWidget {
  const ParticipantsAdminScreen({
    super.key,
    required this.client,
  });

  final Client client;

  @override
  Widget build(BuildContext context) {
    final repo = ParticipantRepository();

    return StreamBuilder<List<Participant>>(
      stream: repo.watchByClient(client.id),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('Error: ${snap.error}'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final list = snap.data!;
        if (list.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'No participants for this client yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Register IDs here before kiosk use. '
                    'All physicians under this client will see the same list.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => showRegisterParticipantDialog(
                      context,
                      clientId: client.id,
                    ),
                    icon: const Icon(Icons.person_add),
                    label: const Text('Add participant'),
                  ),
                ],
              ),
            ),
          );
        }
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (context, i) {
            final p = list[i];
            return ListTile(
              title: Text(p.id),
              subtitle: Text('Client: ${p.clientId}'),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                tooltip: 'Copy ID',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: p.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Copied ${p.id}')),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
