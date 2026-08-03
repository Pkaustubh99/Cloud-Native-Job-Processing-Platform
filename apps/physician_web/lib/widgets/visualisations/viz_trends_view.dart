import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

import 'visualisations_panel.dart';

IconData _trendIcon(VizTrendKind kind, bool higherIsBetter) {
  switch (kind) {
    case VizTrendKind.stable:
      return Icons.horizontal_rule;
    case VizTrendKind.insufficient:
      return Icons.remove;
    case VizTrendKind.better:
      // Symptom scales: lower is better → down arrow; RSES/games → up.
      return higherIsBetter ? Icons.arrow_upward : Icons.arrow_downward;
    case VizTrendKind.watch:
      return higherIsBetter ? Icons.arrow_downward : Icons.arrow_upward;
  }
}

class VizTrendsView extends StatefulWidget {
  const VizTrendsView({super.key, required this.dataset});

  final VizDataset dataset;

  @override
  State<VizTrendsView> createState() => _VizTrendsViewState();
}

class _VizTrendsViewState extends State<VizTrendsView> {
  /// Active test shown on each category card (for multi-test categories).
  final Map<VizCategory, String> _cardTest = {};

  /// Active test plotted on each category chart.
  final Map<VizCategory, String> _chartTest = {};

  Timer? _cycleTimer;

  @override
  void initState() {
    super.initState();
    _initSelections();
    _cycleTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      setState(_advanceCardTests);
    });
  }

  @override
  void didUpdateWidget(covariant VizTrendsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dataset != widget.dataset) {
      _initSelections();
    }
  }

  @override
  void dispose() {
    _cycleTimer?.cancel();
    super.dispose();
  }

  void _initSelections() {
    for (final cat in widget.dataset.categoriesWithData) {
      final ids = widget.dataset.testIdsForCategory(cat);
      if (ids.isEmpty) continue;
      _cardTest.putIfAbsent(cat, () => ids.first);
      _chartTest.putIfAbsent(cat, () => ids.first);
    }
  }

  void _advanceCardTests() {
    for (final cat in widget.dataset.categoriesWithData) {
      final ids = widget.dataset.testIdsForCategory(cat);
      if (ids.length < 2) continue;
      final current = _cardTest[cat] ?? ids.first;
      final i = ids.indexOf(current);
      _cardTest[cat] = ids[(i + 1) % ids.length];
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.dataset.categoriesWithData;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Your Trends', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          'Patterns from kiosk sessions. Cards cycle tests when a category '
          'has more than one.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        _cardsGrid(categories),
        const SizedBox(height: 28),
        Row(
          children: [
            Icon(Icons.show_chart, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text('Score Trends', style: theme.textTheme.titleLarge),
          ],
        ),
        const SizedBox(height: 12),
        for (final cat in categories) ...[
          _categoryChart(cat),
          const SizedBox(height: 20),
        ],
        Text(
          'Bands follow published instrument cutoffs; not a diagnosis. '
          'RSES has no standard clinical cutoff (Rosenberg, 1965).',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _cardsGrid(List<VizCategory> categories) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cross = constraints.maxWidth > 700
            ? 4
            : constraints.maxWidth > 480
                ? 2
                : 2;
        return GridView.count(
          crossAxisCount: cross,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.15,
          children: [
            for (final cat in categories) _TrendCard(
              category: cat,
              dataset: widget.dataset,
              activeTestId: _cardTest[cat] ??
                  widget.dataset.testIdsForCategory(cat).first,
              testIds: widget.dataset.testIdsForCategory(cat),
              onSelectTest: (id) => setState(() => _cardTest[cat] = id),
            ),
          ],
        );
      },
    );
  }

  Widget _categoryChart(VizCategory cat) {
    final ids = widget.dataset.testIdsForCategory(cat);
    final active = _chartTest[cat] ?? ids.first;
    final series = widget.dataset.seriesForTest(active);
    final meta = VizCatalog.metaFor(active);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(cat.displayName, style: theme.textTheme.titleMedium),
            if (ids.length > 1) ...[
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  for (final id in ids)
                    ButtonSegment(
                      value: id,
                      label: Text(
                        TestIds.displayName(id),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                selected: {active},
                onSelectionChanged: (s) =>
                    setState(() => _chartTest[cat] = s.first),
              ),
            ] else
              Text(
                TestIds.displayName(active),
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: series.isEmpty
                  ? const Center(child: Text('No data'))
                  : _ScoreLineChart(
                      series: series,
                      minY: meta?.minScore ?? 0,
                      maxY: meta?.maxScore ?? 100,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({
    required this.category,
    required this.dataset,
    required this.activeTestId,
    required this.testIds,
    required this.onSelectTest,
  });

  final VizCategory category;
  final VizDataset dataset;
  final String activeTestId;
  final List<String> testIds;
  final ValueChanged<String> onSelectTest;

  @override
  Widget build(BuildContext context) {
    final latest = dataset.latestForTest(activeTestId);
    final previous = dataset.previousForTest(activeTestId);
    final theme = Theme.of(context);
    if (latest == null) {
      return const Card(child: SizedBox.shrink());
    }
    final trend = VizScoreExtract.trendBetween(previous, latest);
    final fraction = VizScoreExtract.levelFraction(latest);
    final scoreLabel = latest.score == latest.score.roundToDouble()
        ? '${latest.score.round()}'
        : latest.score.toStringAsFixed(1);

    final chipColor = switch (trend.kind) {
      VizTrendKind.better => Colors.green.shade700,
      VizTrendKind.watch => Colors.orange.shade800,
      VizTrendKind.stable => theme.colorScheme.onSurfaceVariant,
      VizTrendKind.insufficient => theme.colorScheme.onSurfaceVariant,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: Text(
                scoreLabel,
                key: ValueKey('$activeTestId-$scoreLabel'),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(category.displayName, style: theme.textTheme.titleSmall),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: Text(
                TestIds.displayName(activeTestId),
                key: ValueKey(activeTestId),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const Spacer(),
            _LevelBar(fraction: fraction),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  latest.meta.higherIsBetter
                      ? '${latest.meta.minScore.round()}'
                      : '${latest.meta.maxScore.round()}',
                  style: theme.textTheme.labelSmall?.copyWith(color: Colors.red),
                ),
                const Spacer(),
                Text(
                  latest.meta.higherIsBetter
                      ? '${latest.meta.maxScore.round()}'
                      : '${latest.meta.minScore.round()}',
                  style:
                      theme.textTheme.labelSmall?.copyWith(color: Colors.green),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  _trendIcon(trend.kind, latest.meta.higherIsBetter),
                  size: 16,
                  color: chipColor,
                ),
                const SizedBox(width: 4),
                Text(
                  trend.label,
                  style: theme.textTheme.labelLarge?.copyWith(color: chipColor),
                ),
              ],
            ),
            if (testIds.length > 1) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  for (final id in testIds)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: GestureDetector(
                        onTap: () => onSelectTest(id),
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: id == activeTestId
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LevelBar extends StatelessWidget {
  const _LevelBar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final x = (fraction.clamp(0.0, 1.0) * w);
        return SizedBox(
          height: 10,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE53935), Color(0xFFFFB300), Color(0xFF43A047)],
                  ),
                ),
              ),
              Positioned(
                left: (x - 5).clamp(0.0, w - 10),
                top: -2,
                child: Container(
                  width: 10,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: Colors.black54, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScoreLineChart extends StatelessWidget {
  const _ScoreLineChart({
    required this.series,
    required this.minY,
    required this.maxY,
  });

  final List<VizScorePoint> series;
  final double minY;
  final double maxY;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[
      for (var i = 0; i < series.length; i++)
        FlSpot(i.toDouble(), series[i].score),
    ];

    return LineChart(
      LineChartData(
        minY: minY,
        maxY: maxY,
        minX: 0,
        maxX: (series.length - 1).clamp(0, 10000).toDouble(),
        gridData: const FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (v, _) => Text(
                v.round().toString(),
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (v, _) {
                final i = v.round();
                if (i < 0 || i >= series.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    vizFormatDate(series[i].at).replaceAll(RegExp(r',?\s*\d{4}'), ''),
                    style: const TextStyle(fontSize: 10),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touched) => [
              for (final t in touched)
                LineTooltipItem(
                  '${vizFormatDate(series[t.spotIndex].at)}\n'
                  '${TestIds.displayName(series[t.spotIndex].testId)}: '
                  '${series[t.spotIndex].score.round()}',
                  const TextStyle(color: Colors.white, fontSize: 12),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: series.length > 2,
            barWidth: 3,
            color: Theme.of(context).colorScheme.primary,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }
}
