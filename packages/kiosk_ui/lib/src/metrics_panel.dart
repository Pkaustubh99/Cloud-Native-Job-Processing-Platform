import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';

/// Displays flattened metrics in a table with optional visibility filtering.
class MetricsPanel extends StatelessWidget {
  const MetricsPanel({
    super.key,
    required this.testId,
    required this.rawMetrics,
    this.metricVisibility = const {},
    this.showAll = false,
    this.includeTestNameInLabels = false,
  });

  final String testId;
  final Map<String, dynamic> rawMetrics;
  final Map<String, bool> metricVisibility;
  final bool showAll;
  final bool includeTestNameInLabels;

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

    final theme = Theme.of(context);
    final divider = theme.dividerColor;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(2),
          1: FlexColumnWidth(3),
        },
        border: TableBorder(
          horizontalInside: BorderSide(color: divider),
          top: BorderSide(color: divider),
          bottom: BorderSide(color: divider),
        ),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
            ),
            children: [
              _headerCell('Metric', theme),
              _headerCell('Value', theme),
            ],
          ),
          for (final entry in entries)
            TableRow(
              children: [
                _dataCell(
                  MetricRegistry.displayLabel(
                    entry.key,
                    includeTestName: includeTestNameInLabels,
                  ),
                  theme,
                ),
                _dataCell(
                  MetricRegistry.formatValue(entry.key, entry.value),
                  theme,
                  isValue: true,
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _headerCell(String text, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _dataCell(String text, ThemeData theme, {bool isValue = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Text(
        text,
        style: isValue
            ? theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)
            : theme.textTheme.bodyMedium,
      ),
    );
  }
}
