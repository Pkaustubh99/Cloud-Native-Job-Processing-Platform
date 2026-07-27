import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';
import 'client_feedback_screen.dart';
import 'join_code_dialog.dart';
import 'participants_admin_screen.dart';
import 'physician_detail_screen.dart';
import 'test_buckets_tab.dart';

class ClientDetailScreen extends StatefulWidget {
  const ClientDetailScreen({super.key, required this.client});

  final Client client;

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  Client get client => widget.client;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final physicians = PhysicianRepository();
    final tabIndex = _tabController.index;

    return Scaffold(
      appBar: AppBar(
        title: Text(client.name),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ClientFeedbackScreen(client: client),
              ),
            ),
            tooltip: 'Report feedback',
            icon: const Icon(Icons.reviews_outlined),
          ),
          IconButton(
            onPressed: () => _showJoinCode(context),
            tooltip: 'Clinic join code',
            icon: const Icon(Icons.key_outlined),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Physicians'),
            Tab(text: 'Test buckets'),
            Tab(text: 'Participants'),
          ],
        ),
      ),
      floatingActionButton: switch (tabIndex) {
        0 => FloatingActionButton(
            onPressed: () => _addPhysician(context, physicians),
            tooltip: 'Add physician',
            child: const Icon(Icons.person_add),
          ),
        1 => FloatingActionButton(
            onPressed: () => TestBucketsTab.showCreateDialog(
              context,
              clientId: client.id,
            ),
            tooltip: 'Create test bucket',
            child: const Icon(Icons.add),
          ),
        _ => null,
      },
      body: TabBarView(
        controller: _tabController,
        children: [
          StreamBuilder(
            stream: physicians.watchByClient(client.id),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final list = snap.data!;
              if (list.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No physicians yet.\n\n'
                      'Tap + to register a physician account.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final p = list[i];
                  return ListTile(
                    title: Text(p.displayName),
                    subtitle: Text(p.email),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PhysicianDetailScreen(
                          client: client,
                          physician: p,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          TestBucketsTab(client: client),
          ParticipantsAdminScreen(client: client),
        ],
      ),
    );
  }

  /// Shows the clinic's join code, generating one if this clinic predates them.
  Future<void> _showJoinCode(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var code = client.joinCode;
    if (code == null || code.isEmpty) {
      try {
        code = await ClientRepository().regenerateJoinCode(
          clientId: client.id,
          clinicName: client.name,
        );
      } catch (e) {
        messenger.showSnackBar(SnackBar(content: Text('$e')));
        return;
      }
    }
    if (!context.mounted) return;
    await showJoinCodeDialog(
      context,
      clinicName: client.name,
      joinCode: code,
      isNewClinic: false,
    );
  }

  Future<void> _addPhysician(
    BuildContext context,
    PhysicianRepository repo,
  ) async {
    final email = TextEditingController();
    final name = TextEditingController();
    final password = TextEditingController();
    var submitting = false;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Register physician'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Creates a login for physician web and the Android kiosk. '
                  'Share the temporary password securely.',
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'Display name',
                    border: OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.words,
                  enabled: !submitting,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: email,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  enabled: !submitting,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: password,
                  decoration: const InputDecoration(
                    labelText: 'Temporary password',
                    border: OutlineInputBorder(),
                    helperText: 'Minimum 6 characters',
                  ),
                  obscureText: true,
                  enabled: !submitting,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: submitting
                  ? null
                  : () async {
                      if (name.text.trim().isEmpty ||
                          email.text.trim().isEmpty ||
                          password.text.length < 6) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Fill all fields; password must be at least 6 characters.',
                            ),
                          ),
                        );
                        return;
                      }
                      setDialogState(() => submitting = true);
                      try {
                        await repo.createPhysicianAccount(
                          clientId: client.id,
                          email: email.text.trim(),
                          displayName: name.text.trim(),
                          temporaryPassword: password.text,
                        );
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } catch (e) {
                        setDialogState(() => submitting = false);
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('$e')),
                          );
                        }
                      }
                    },
              child: submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create account'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Physician account created')),
      );
    }
  }
}
