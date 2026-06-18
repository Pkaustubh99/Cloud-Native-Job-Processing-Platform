import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

class TestBucketsTab extends StatelessWidget {
  const TestBucketsTab({super.key, required this.client});

  final Client client;

  @override
  Widget build(BuildContext context) {
    final repo = TestBucketRepository();

    return StreamBuilder<List<TestBucket>>(
      stream: repo.watchByClient(client.id),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('Error loading buckets: ${snap.error}'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final buckets = snap.data!;
        if (buckets.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'No test buckets yet.\n\n'
                'Create labeled presets of tests that physicians '
                'can apply to their kiosk sessions.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: buckets.length,
          itemBuilder: (context, i) {
            final bucket = buckets[i];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text(bucket.name),
                subtitle: Text(
                  bucket.testIds.map(TestIds.displayName).join(', '),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (action) async {
                    switch (action) {
                      case 'edit':
                        await _showBucketDialog(
                          context,
                          clientId: client.id,
                          bucket: bucket,
                        );
                      case 'delete':
                        await _confirmDelete(context, client.id, bucket);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static Future<void> showCreateDialog(
    BuildContext context, {
    required String clientId,
  }) {
    return _showBucketDialog(context, clientId: clientId);
  }

  static Future<void> _confirmDelete(
    BuildContext context,
    String clientId,
    TestBucket bucket,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete bucket?'),
        content: Text(
          'Delete "${bucket.name}"? Physicians will no longer see this preset.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await TestBucketRepository().delete(
        clientId: clientId,
        bucketId: bucket.id,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bucket deleted')),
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

  static Future<void> _showBucketDialog(
    BuildContext context, {
    required String clientId,
    TestBucket? bucket,
  }) async {
    final nameController = TextEditingController(text: bucket?.name ?? '');
    final selected = List<String>.from(
      bucket?.testIds ?? const [],
    );
    var submitting = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(bucket == null ? 'Create test bucket' : 'Edit test bucket'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Label',
                      hintText: 'e.g. Depression screening',
                      border: OutlineInputBorder(),
                    ),
                    enabled: !submitting,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tests in this bucket',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  ..._testCheckboxes(
                    selected: selected,
                    enabled: !submitting,
                    onChanged: (id, checked) {
                      setDialogState(() {
                        if (checked) {
                          if (!selected.contains(id)) selected.add(id);
                        } else {
                          selected.remove(id);
                        }
                      });
                    },
                  ),
                ],
              ),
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
                      if (nameController.text.trim().isEmpty ||
                          selected.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Enter a label and select at least one test.',
                            ),
                          ),
                        );
                        return;
                      }
                      setDialogState(() => submitting = true);
                      try {
                        final repo = TestBucketRepository();
                        final normalized =
                            TestIds.normalizeEnabledTestIds(selected);
                        if (bucket == null) {
                          await repo.create(
                            clientId: clientId,
                            name: nameController.text,
                            testIds: normalized,
                          );
                        } else {
                          await repo.update(
                            clientId: clientId,
                            bucketId: bucket.id,
                            name: nameController.text,
                            testIds: normalized,
                          );
                        }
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
                  : Text(bucket == null ? 'Create' : 'Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(bucket == null ? 'Bucket created' : 'Bucket updated'),
        ),
      );
    }
  }

  static List<Widget> _testCheckboxes({
    required List<String> selected,
    required bool enabled,
    required void Function(String id, bool checked) onChanged,
  }) {
    Widget section(String title, List<String> ids) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          for (final id in ids)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(TestIds.displayName(id)),
              value: selected.contains(id),
              onChanged: enabled
                  ? (v) => onChanged(id, v == true)
                  : null,
            ),
        ],
      );
    }

    return [
      section('Questionnaires', TestIds.questionnaires),
      section('Games', TestIds.games),
    ];
  }
}