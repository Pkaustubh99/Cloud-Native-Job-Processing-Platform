import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

/// Lists client test buckets; [onApply] receives normalized test IDs.
class TestBucketApplySection extends StatelessWidget {
  const TestBucketApplySection({
    super.key,
    required this.clientId,
    required this.onApply,
    this.title = 'Apply a bucket',
    this.emptyMessage =
        'No test buckets configured for this organization yet.',
    this.contentPadding = EdgeInsets.zero,
  });

  final String clientId;
  final void Function(List<String> testIds) onApply;
  final String title;
  final String emptyMessage;
  final EdgeInsetsGeometry contentPadding;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<TestBucket>>(
      stream: TestBucketRepository().watchByClient(clientId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        if (snap.hasError) {
          return Padding(
            padding: contentPadding,
            child: Text('Could not load buckets: ${snap.error}'),
          );
        }

        final buckets = snap.data ?? const [];
        if (buckets.isEmpty) {
          return Padding(
            padding: contentPadding,
            child: Text(
              emptyMessage,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: contentPadding,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            for (final bucket in buckets)
              ListTile(
                contentPadding: contentPadding,
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(bucket.name),
                subtitle: Text(
                  bucket.testIds.map(TestIds.displayName).join(', '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => onApply(bucket.testIds),
              ),
          ],
        );
      },
    );
  }
}
