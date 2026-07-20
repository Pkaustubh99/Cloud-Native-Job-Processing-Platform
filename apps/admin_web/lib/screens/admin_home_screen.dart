import 'package:flutter/material.dart';
import 'package:kiosk_data/kiosk_data.dart';

import 'client_detail_screen.dart';
import 'join_code_dialog.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key, required this.onSignOut});

  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final clients = ClientRepository();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clients'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: onSignOut,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addClient(context, clients),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder(
        stream: clients.watchAll(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(child: Text('No clients yet.'));
          }
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, i) {
              final c = list[i];
              return ListTile(
                title: Text(c.name),
                subtitle: Text(c.id),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ClientDetailScreen(client: c),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _addClient(BuildContext context, ClientRepository repo) async {
    final nameController = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New client'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Client name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Create')),
        ],
      ),
    );
    if (ok == true && nameController.text.trim().isNotEmpty) {
      final created = await repo.create(name: nameController.text.trim());
      if (!context.mounted) return;
      await showJoinCodeDialog(
        context,
        clinicName: nameController.text.trim(),
        joinCode: created.joinCode,
      );
    }
  }
}
