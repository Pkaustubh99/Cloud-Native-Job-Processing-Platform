import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';

/// Displays flattened metrics with optional physician visibility filtering.
class MetricsPanel extends StatelessWidget {
  const MetricsPanel({
    super.key,
    required this.testId,
    required this.rawMetrics,
    this.metricVisibility = const {},
    this.showAll = false,
  });

  final String testId;
  final Map<String, dynamic> rawMetrics;
  final Map<String, bool> metricVisibility;
  final bool showAll;

  @override
  Widget build(BuildContext context) {
    final flat = MetricRegistry.flattenTestMetrics(testId, rawMetrics);
    final visible = MetricRegistry.filterMetrics(
      flat,
      metricVisibility,
      showAll: showAll,
    );

    if (visible.isEmpty) {
      return const Center(child: Text('No metrics available for this test.'));
    }

    final entries = visible.entries.toList()
      ..sort(
        (a, b) => MetricRegistry.displaySortOrder(a.key)
            .compareTo(MetricRegistry.displaySortOrder(b.key)),
      );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: entries
          .map(
            (e) => Card(
              child: ListTile(
                title: Text(MetricRegistry.displayLabel(e.key)),
                subtitle: Text(MetricRegistry.formatValue(e.key, e.value)),
              ),
            ),
          )
          .toList(),
    );
  }
}
