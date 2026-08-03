import 'package:kiosk_core/kiosk_core.dart';

/// One scored observation from a kiosk session result.
class VizScorePoint {
  const VizScorePoint({
    required this.sessionId,
    required this.testId,
    required this.at,
    required this.score,
    this.band,
    this.displayDetail,
  });

  final String sessionId;
  final String testId;
  final DateTime at;
  final double score;
  final String? band;

  /// Extra line for games (e.g. longest span) when score alone is incomplete.
  final String? displayDetail;

  VizTestMeta get meta =>
      VizCatalog.metaFor(testId) ??
      const VizTestMeta(
        testId: '',
        category: VizCategory.other,
        maxScore: 100,
        minScore: 0,
        higherIsBetter: true,
        hasSeverityBand: false,
      );

  VizCategory get category => VizCatalog.categoryFor(testId);
}

enum VizTrendKind { better, watch, stable, insufficient }

class VizTrend {
  const VizTrend(this.kind);

  final VizTrendKind kind;

  String get label => switch (kind) {
        VizTrendKind.better => 'Better',
        VizTrendKind.watch => 'Watch',
        VizTrendKind.stable => 'Stable',
        VizTrendKind.insufficient => '—',
      };
}

/// Extracts a primary numeric score from raw session result metrics.
abstract final class VizScoreExtract {
  static VizScorePoint? fromResult({
    required String sessionId,
    required TestResultRecord result,
    required DateTime fallbackAt,
  }) {
    final testId = result.testId;
    final meta = VizCatalog.metaFor(testId);
    final metrics = result.metrics;
    final at = result.completedAt ?? fallbackAt;

    if (TestIds.isGame(testId)) {
      return _fromGame(
        sessionId: sessionId,
        testId: testId,
        at: at,
        metrics: metrics,
        meta: meta,
      );
    }

    final total = _asDouble(metrics['totalScore']);
    if (total == null) return null;

    final band = metrics['severityBand'] as String?;
    return VizScorePoint(
      sessionId: sessionId,
      testId: testId,
      at: at,
      score: total,
      band: band,
    );
  }

  static VizScorePoint? _fromGame({
    required String sessionId,
    required String testId,
    required DateTime at,
    required Map<String, dynamic> metrics,
    required VizTestMeta? meta,
  }) {
    double? score;
    String? detail;

    switch (testId) {
      case TestIds.goNoGo:
        score = _asDouble(metrics['inhibitionScore']);
        detail = score != null ? 'Inhibition ${score.round()}' : null;
      case TestIds.attention:
        score = _asDouble(metrics['accuracy']);
        final span = metrics['longestSequence'] ?? metrics['averageSpan'];
        detail = [
          if (span != null) 'Longest $span',
          if (score != null) 'Accuracy ${score.round()}%',
        ].join(' · ');
      case TestIds.memory:
      case TestIds.digitSpanBack:
        score = _asDouble(metrics['accuracy']);
        final span = metrics['longestSpan'];
        detail = [
          if (span != null) 'Longest $span',
          if (score != null) 'Accuracy ${score.round()}%',
        ].join(' · ');
      case TestIds.counting:
        score = _asDouble(metrics['accuracy']);
        detail = score != null ? 'Accuracy ${score.round()}%' : null;
      default:
        score = _asDouble(metrics['accuracy']) ??
            _asDouble(metrics['inhibitionScore']) ??
            _asDouble(metrics['totalScore']);
    }

    if (score == null) return null;
    return VizScorePoint(
      sessionId: sessionId,
      testId: testId,
      at: at,
      score: score,
      displayDetail: detail?.isEmpty == true ? null : detail,
    );
  }

  static double? _asDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static VizTrend trendBetween(VizScorePoint? previous, VizScorePoint current) {
    if (previous == null) {
      return const VizTrend(VizTrendKind.insufficient);
    }

    final meta = current.meta;
    final prevBand = previous.band;
    final curBand = current.band;
    if (prevBand != null &&
        prevBand.isNotEmpty &&
        curBand != null &&
        curBand.isNotEmpty) {
      final prevRank = VizCatalog.bandRank(current.testId, prevBand);
      final curRank = VizCatalog.bandRank(current.testId, curBand);
      if (prevRank != null && curRank != null) {
        // Lower rank is better for symptom scales.
        if (curRank < prevRank) return const VizTrend(VizTrendKind.better);
        if (curRank > prevRank) return const VizTrend(VizTrendKind.watch);
        return const VizTrend(VizTrendKind.stable);
      }
    }

    final delta = current.score - previous.score;
    const eps = 0.5;
    if (delta.abs() < eps) return const VizTrend(VizTrendKind.stable);
    final improved = meta.higherIsBetter ? delta > 0 : delta < 0;
    return VizTrend(improved ? VizTrendKind.better : VizTrendKind.watch);
  }

  /// Position on red(worst)→green(best) bar in 0..1.
  static double levelFraction(VizScorePoint point) {
    final meta = point.meta;
    final span = meta.maxScore - meta.minScore;
    if (span <= 0) return 0.5;
    final t = ((point.score - meta.minScore) / span).clamp(0.0, 1.0);
    return meta.higherIsBetter ? t : 1.0 - t;
  }

  static String formatScoreLine(VizScorePoint point) {
    final name = TestIds.displayName(point.testId);
    final cat = point.category.displayName;
    if (point.displayDetail != null && TestIds.isGame(point.testId)) {
      return '$name ($cat): ${point.displayDetail}';
    }
    final max = point.meta.maxScore == point.meta.maxScore.roundToDouble()
        ? point.meta.maxScore.round().toString()
        : point.meta.maxScore.toString();
    final scoreStr = point.score == point.score.roundToDouble()
        ? point.score.round().toString()
        : point.score.toStringAsFixed(1);
    final band = VizCatalog.humanizeBand(point.band);
    final base = '$name ($cat): $scoreStr/$max';
    if (band.isEmpty) return base;
    return '$base — $band';
  }
}
