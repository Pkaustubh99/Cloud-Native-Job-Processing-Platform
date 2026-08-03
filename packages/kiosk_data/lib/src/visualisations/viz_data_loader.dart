import 'package:kiosk_core/kiosk_core.dart';

import '../session_repository.dart';
import 'viz_score_extract.dart';

/// Aggregated kiosk session scores for Visualisations.
class VizDataset {
  const VizDataset({required this.points});

  final List<VizScorePoint> points;

  bool get isEmpty => points.isEmpty;

  /// Sessions grouped newest-first for By date.
  List<VizDateGroup> get byDateGroups {
    final bySession = <String, List<VizScorePoint>>{};
    final sessionAt = <String, DateTime>{};
    for (final p in points) {
      bySession.putIfAbsent(p.sessionId, () => []).add(p);
      final prev = sessionAt[p.sessionId];
      if (prev == null || p.at.isAfter(prev)) {
        sessionAt[p.sessionId] = p.at;
      }
    }
    final ids = bySession.keys.toList()
      ..sort((a, b) => sessionAt[b]!.compareTo(sessionAt[a]!));
    return [
      for (final id in ids)
        VizDateGroup(
          sessionId: id,
          at: sessionAt[id]!,
          points: List.of(bySession[id]!)
            ..sort((a, b) => a.testId.compareTo(b.testId)),
        ),
    ];
  }

  /// Categories that have at least one point.
  List<VizCategory> get categoriesWithData {
    final set = <VizCategory>{};
    for (final p in points) {
      set.add(p.category);
    }
    final order = VizCategory.values;
    return order.where(set.contains).toList();
  }

  List<String> testIdsForCategory(VizCategory category) {
    final ids = points
        .where((p) => p.category == category)
        .map((p) => p.testId)
        .toSet()
        .toList()
      ..sort();
    return ids;
  }

  /// Chronological (oldest→newest) series for one test.
  List<VizScorePoint> seriesForTest(String testId) {
    final list = points.where((p) => p.testId == testId).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    return list;
  }

  VizScorePoint? latestForTest(String testId) {
    final series = seriesForTest(testId);
    return series.isEmpty ? null : series.last;
  }

  VizScorePoint? previousForTest(String testId) {
    final series = seriesForTest(testId);
    if (series.length < 2) return null;
    return series[series.length - 2];
  }
}

class VizDateGroup {
  const VizDateGroup({
    required this.sessionId,
    required this.at,
    required this.points,
  });

  final String sessionId;
  final DateTime at;
  final List<VizScorePoint> points;
}

abstract final class VizDataLoader {
  static Future<VizDataset> load({
    required SessionRepository sessions,
    required String clientId,
    required String participantId,
    required String physicianId,
  }) async {
    final sessionList = await sessions
        .watchSessionsForParticipant(
          clientId: clientId,
          participantId: participantId,
          physicianId: physicianId,
        )
        .first;

    final points = <VizScorePoint>[];
    for (final session in sessionList) {
      final results = await sessions.listResultsForSession(session.id);
      final fallbackAt = session.startedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      for (final result in results) {
        final point = VizScoreExtract.fromResult(
          sessionId: session.id,
          result: result,
          fallbackAt: fallbackAt,
        );
        if (point != null) points.add(point);
      }
    }
    return VizDataset(points: points);
  }
}
