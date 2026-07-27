import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

/// The graphical patient summary, styled after the clinical report mockup:
/// stat tiles, a questionnaire radar (per week), and an EMA bar chart (per week).
/// Electrophysiology (EEG) is shown as a placeholder — no EEG data is wired in
/// yet. Everything here is built from the patient's real MindCheck activity.
class PatientDashboard extends StatelessWidget {
  const PatientDashboard({
    super.key,
    required this.data,
    this.predictionPercent,
  });

  final PatientDashboardData data;

  /// Optional response-prediction % to show in the stat column (beta).
  final int? predictionPercent;

  // Per-week series colours, matching the mockup (yellow / magenta / purple…).
  static const _weekColors = [
    Color(0xFFF4C430),
    Color(0xFFE1258F),
    Color(0xFF9B4DCA),
    Color(0xFF4FC3F7),
    Color(0xFF66BB6A),
  ];

  Color _weekColor(int i) => _weekColors[i % _weekColors.length];

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const _DarkCard(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No MindCheck activity yet to chart.',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 900;
        final stats = _statsColumn(context);
        final questionnaire = _questionnaireCard(context);
        final ema = _emaCard(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              // Fixed height so the charts inside get bounded constraints; a
              // Row/IntrinsicHeight in a scroll view would otherwise be given
              // unbounded height and assert.
              SizedBox(
                height: 300,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 2, child: stats),
                    Expanded(flex: 3, child: questionnaire),
                    Expanded(flex: 3, child: _electroPlaceholder()),
                  ],
                ),
              )
            else ...[
              stats,
              questionnaire,
              _electroPlaceholder(),
            ],
            ema,
            if (wide)
              SizedBox(
                height: 260,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _journalCard(context)),
                    Expanded(child: _gamesCard(context)),
                  ],
                ),
              )
            else ...[
              _journalCard(context),
              _gamesCard(context),
            ],
          ],
        );
      },
    );
  }

  Widget _statsColumn(BuildContext context) {
    return _DarkCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _statRow('${data.questionnaireCount}', 'Questionnaires recorded'),
            const SizedBox(height: 12),
            _statRow('${data.emaCount}', 'EMA check-ins'),
            const SizedBox(height: 12),
            _statRow('${data.journalCount}', 'Journal entries'),
            const SizedBox(height: 12),
            _statRow('${data.gamesCount}', 'Games played'),
            const Divider(color: Colors.white24, height: 28),
            if (predictionPercent != null) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('$predictionPercent%',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('Probability of response\n(beta)',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ),
                ],
              ),
              const Divider(color: Colors.white24, height: 28),
            ],
            _statRow('${data.daysSinceStart}', 'Days of activity'),
          ],
        ),
      ),
    );
  }

  Widget _statRow(String value, String label) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 46,
          child: Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ),
      ],
    );
  }

  // ── Questionnaire radar (one polygon per week) ─────────────────────────────
  Widget _questionnaireCard(BuildContext context) {
    const axes = ['PHQ-9', 'GAD-7', 'PSS', 'RSES'];
    // Weeks that actually have at least one questionnaire value.
    final weekIdxs = <int>[];
    for (var w = 0; w < data.weekLabels.length; w++) {
      final any = axes.any((a) => (data.questionnaireByWeek[a]?[w]) != null);
      if (any) weekIdxs.add(w);
    }

    Widget chart;
    if (weekIdxs.isEmpty) {
      chart = const Center(
        child: Text('No questionnaire scores yet.',
            style: TextStyle(color: Colors.white54)),
      );
    } else {
      chart = RadarChart(
        RadarChartData(
          radarBackgroundColor: Colors.transparent,
          radarBorderData: const BorderSide(color: Colors.white24),
          gridBorderData: const BorderSide(color: Colors.white12),
          tickBorderData: const BorderSide(color: Colors.white12),
          ticksTextStyle:
              const TextStyle(color: Colors.transparent, fontSize: 1),
          tickCount: 4,
          titleTextStyle:
              const TextStyle(color: Colors.white70, fontSize: 11),
          getTitle: (index, angle) =>
              RadarChartTitle(text: axes[index % axes.length]),
          dataSets: [
            for (final w in weekIdxs)
              RadarDataSet(
                fillColor: _weekColor(w).withValues(alpha: 0.18),
                borderColor: _weekColor(w),
                borderWidth: 2,
                entryRadius: 2,
                dataEntries: [
                  for (final a in axes)
                    RadarEntry(
                      value: _norm(a, data.questionnaireByWeek[a]?[w]),
                    ),
                ],
              ),
          ],
        ),
      );
    }

    return _DarkCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Questionnaires',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            _weekLegend(weekIdxs),
            const SizedBox(height: 8),
            SizedBox(height: 150, child: chart),
          ],
        ),
      ),
    );
  }

  /// Normalizes a raw score to 0–1 against its clinical max (radar axes share a
  /// 0–1 scale so different instruments are comparable).
  double _norm(String axis, double? value) {
    if (value == null) return 0;
    final max = PatientDashboardData.questionnaireMax[axis] ?? 1;
    return (value / max).clamp(0, 1).toDouble();
  }

  // ── EMA grouped bars (one bar per week within each metric) ─────────────────
  Widget _emaCard(BuildContext context) {
    const metrics = ['Mood', 'Distress', 'Energy', 'Sleep'];
    final weekIdxs = <int>[];
    for (var w = 0; w < data.weekLabels.length; w++) {
      final any = metrics.any((m) => (data.emaByWeek[m]?[w]) != null);
      if (any) weekIdxs.add(w);
    }

    Widget chart;
    if (weekIdxs.isEmpty) {
      chart = const Center(
        child: Text('No EMA check-ins yet.',
            style: TextStyle(color: Colors.white54)),
      );
    } else {
      chart = BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 10,
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: true, reservedSize: 28),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  if (i < 0 || i >= metrics.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(metrics[i],
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11)),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var m = 0; m < metrics.length; m++)
              BarChartGroupData(
                x: m,
                barRods: [
                  for (final w in weekIdxs)
                    BarChartRodData(
                      toY: data.emaByWeek[metrics[m]]?[w] ?? 0,
                      color: _weekColor(w),
                      width: 10,
                      borderRadius: BorderRadius.circular(2),
                    ),
                ],
              ),
          ],
        ),
      );
    }

    return _DarkCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ecological Momentary Assessment (0–10)',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            _weekLegend(weekIdxs),
            const SizedBox(height: 8),
            SizedBox(height: 240, child: chart),
          ],
        ),
      ),
    );
  }

  // ── Journal emotional balance (positive vs negative per week) ──────────────
  Widget _journalCard(BuildContext context) {
    final weekIdxs = <int>[];
    for (var w = 0; w < data.weekLabels.length; w++) {
      if (data.journalPositiveByWeek[w] + data.journalNegativeByWeek[w] > 0) {
        weekIdxs.add(w);
      }
    }
    Widget chart;
    if (weekIdxs.isEmpty) {
      chart = const Center(
        child: Text('No journal emotions yet.',
            style: TextStyle(color: Colors.white54)),
      );
    } else {
      final maxY = [
        for (final w in weekIdxs)
          data.journalPositiveByWeek[w] + data.journalNegativeByWeek[w],
      ].fold<int>(1, (a, b) => a > b ? a : b);
      chart = BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY.toDouble(),
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 24)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  if (i < 0 || i >= weekIdxs.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(data.weekLabels[weekIdxs[i]],
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 10)),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < weekIdxs.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  // Stacked: positive (green) over negative (red).
                  BarChartRodData(
                    toY: (data.journalPositiveByWeek[weekIdxs[i]] +
                            data.journalNegativeByWeek[weekIdxs[i]])
                        .toDouble(),
                    width: 16,
                    borderRadius: BorderRadius.circular(2),
                    rodStackItems: [
                      BarChartRodStackItem(
                          0,
                          data.journalNegativeByWeek[weekIdxs[i]].toDouble(),
                          const Color(0xFFE1258F)),
                      BarChartRodStackItem(
                          data.journalNegativeByWeek[weekIdxs[i]].toDouble(),
                          (data.journalNegativeByWeek[weekIdxs[i]] +
                                  data.journalPositiveByWeek[weekIdxs[i]])
                              .toDouble(),
                          const Color(0xFF66BB6A)),
                    ],
                  ),
                ],
              ),
          ],
        ),
      );
    }
    return _DarkCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Journal emotions',
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('● positive   ● negative',
                  style: TextStyle(color: Colors.white54, fontSize: 11)),
            ),
            const SizedBox(height: 8),
            SizedBox(height: 150, child: chart),
          ],
        ),
      ),
    );
  }

  // ── Cognitive games (avg accuracy % per week) ──────────────────────────────
  Widget _gamesCard(BuildContext context) {
    final weekIdxs = <int>[];
    for (var w = 0; w < data.weekLabels.length; w++) {
      if (data.gameAccuracyByWeek[w] != null) weekIdxs.add(w);
    }
    Widget chart;
    if (weekIdxs.isEmpty) {
      chart = const Center(
        child: Text('No games played yet.',
            style: TextStyle(color: Colors.white54)),
      );
    } else {
      chart = BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: 100,
          gridData: const FlGridData(show: true, drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 28)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, meta) {
                  final i = v.toInt();
                  if (i < 0 || i >= weekIdxs.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(data.weekLabels[weekIdxs[i]],
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 10)),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < weekIdxs.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: data.gameAccuracyByWeek[weekIdxs[i]]!,
                    color: _weekColor(weekIdxs[i]),
                    width: 16,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ],
              ),
          ],
        ),
      );
    }
    return _DarkCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cognitive games — accuracy %',
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SizedBox(height: 150, child: chart),
          ],
        ),
      ),
    );
  }

  Widget _electroPlaceholder() {
    return _DarkCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text('Electrophysiology',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            SizedBox(
              height: 150,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.monitor_heart_outlined,
                        color: Colors.white38, size: 36),
                    SizedBox(height: 8),
                    Text('EEG not yet connected',
                        style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekLegend(List<int> weekIdxs) {
    if (weekIdxs.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 12,
        children: [
          for (final w in weekIdxs)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 10, height: 10, color: _weekColor(w)),
                const SizedBox(width: 4),
                Text(data.weekLabels[w],
                    style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
        ],
      ),
    );
  }
}

class _DarkCard extends StatelessWidget {
  const _DarkCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
