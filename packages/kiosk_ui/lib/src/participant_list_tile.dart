import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'participant_actions.dart';

/// Participant row with edit-name and delete actions.
class ParticipantListTile extends StatelessWidget {
  const ParticipantListTile({
    super.key,
    required this.participant,
    required this.clientId,
    required this.onTap,
    this.selected = false,
    this.dense = true,
    this.onDeleted,
    this.trailing,
  });

  final Participant participant;
  final String clientId;
  final VoidCallback onTap;
  final bool selected;
  final bool dense;
  final VoidCallback? onDeleted;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: dense,
      selected: selected,
      title: Text(
        participant.label,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        participant.id,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
      trailing: trailing ??
          PopupMenuButton<String>(
            onSelected: (action) async {
              switch (action) {
                case 'edit':
                  await showEditParticipantNameDialog(
                    context,
                    participant: participant,
                    clientId: clientId,
                  );
                case 'delete':
                  await deleteParticipantWithConfirmation(
                    context,
                    participant: participant,
                    clientId: clientId,
                    onDeleted: onDeleted,
                  );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Edit name'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete_outline),
                  title: Text('Delete'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
    );
  }
}
