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
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No participants for this client yet.\n\n'
                'Participants are created automatically when they '
                'enter their ID on the Android kiosk.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
          );
        }
        return ListView.builder(
          itemCount: list.length,
          itemBuilder: (context, i) {
            final p = list[i];
            return ParticipantListTile(
              participant: p,
              clientId: client.id,
              dense: false,
              onTap: () {
                Clipboard.setData(ClipboardData(text: p.id));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Copied ID ${p.id}')),
                );
              },
            );
          },
        );
      },
    );
  }
}
