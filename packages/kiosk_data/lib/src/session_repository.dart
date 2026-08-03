import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';

class SessionRepository {
  SessionRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Future<String> startSession({
    required String participantId,
    required String physicianId,
    required String clientId,
    required List<String> testIds,
    required String locale,
    String note = '',
  }) async {
    final ref = _db.collection(FirestoreCollections.sessions).doc();
    await ref.set({
      'participantId': participantId,
      'physicianId': physicianId,
      'clientId': clientId,
      'testIds': testIds,
      'locale': locale,
      if (note.trim().isNotEmpty) 'note': note.trim(),
      'startedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> updateSessionNote({
    required String sessionId,
    required String note,
  }) async {
    await _db.collection(FirestoreCollections.sessions).doc(sessionId).update({
      'note': note.trim(),
      'noteUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveTestResult({
    required String sessionId,
    required String testId,
    required String participantId,
    required String physicianId,
    required String clientId,
    required Map<String, dynamic> metrics,
  }) async {
    await _db
        .collection(FirestoreCollections.sessions)
        .doc(sessionId)
        .collection(FirestoreCollections.results)
        .doc(testId)
        .set({
      'testId': testId,
      'participantId': participantId,
      'physicianId': physicianId,
      'clientId': clientId,
      'metrics': metrics,
      'collectedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> completeSession(String sessionId) async {
    await _db.collection(FirestoreCollections.sessions).doc(sessionId).update({
      'completedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Writes dated demo sessions + results for Visualisations QA (physician client).
  /// Safe to call multiple times (creates additional sessions each run).
  Future<int> seedVizDemoSessions({
    required String participantId,
    required String physicianId,
    required String clientId,
    String? authUid,
  }) async {
    // Self-heal missing physicians/{id}.authUid so ownsPhysician(authUid) works.
    if (authUid != null && authUid.isNotEmpty) {
      final physicianRef =
          _db.collection(FirestoreCollections.physicians).doc(physicianId);
      final snap = await physicianRef.get();
      final existing = snap.data()?['authUid'] as String? ?? '';
      if (snap.exists && existing.isEmpty) {
        try {
          await physicianRef.update({'authUid': authUid});
        } catch (_) {
          // Non-fatal — session create may still succeed via users.physicianId.
        }
      }
    }

    final now = DateTime.now();
    DateTime daysAgo(int n) {
      final d = now.subtract(Duration(days: n));
      return DateTime(d.year, d.month, d.day, 10);
    }

    String phq9Band(int s) {
      if (s <= 4) return 'minimal';
      if (s <= 9) return 'mild';
      if (s <= 14) return 'moderate';
      if (s <= 19) return 'moderately_severe';
      return 'severe';
    }

    String gad7Band(int s) {
      if (s <= 4) return 'minimal';
      if (s <= 9) return 'mild';
      if (s <= 14) return 'moderate';
      return 'severe';
    }

    String pssBand(int s) {
      if (s <= 13) return 'low';
      if (s <= 26) return 'moderate';
      return 'high';
    }

    final plan = <({
      DateTime at,
      String note,
      List<({String id, Map<String, dynamic> metrics})> tests,
    })>[
      (
        at: daysAgo(60),
        note: 'Seed: baseline',
        tests: [
          (
            id: TestIds.phq9,
            metrics: {
              'totalScore': 9,
              'severityBand': phq9Band(9),
              'totalDurationMs': 130000,
              'items': <dynamic>[],
            },
          ),
          (
            id: TestIds.gad7,
            metrics: {
              'totalScore': 6,
              'severityBand': gad7Band(6),
              'totalDurationMs': 110000,
              'items': <dynamic>[],
            },
          ),
          (
            id: TestIds.pss,
            metrics: {
              'totalScore': 13,
              'severityBand': pssBand(13),
              'totalDurationMs': 140000,
              'items': <dynamic>[],
            },
          ),
        ],
      ),
      (
        at: daysAgo(45),
        note: 'Seed: stress only',
        tests: [
          (
            id: TestIds.pss,
            metrics: {
              'totalScore': 13,
              'severityBand': pssBand(13),
              'totalDurationMs': 120000,
              'items': <dynamic>[],
            },
          ),
        ],
      ),
      (
        at: daysAgo(30),
        note: 'Seed: mood elevated',
        tests: [
          (
            id: TestIds.phq9,
            metrics: {
              'totalScore': 18,
              'severityBand': phq9Band(18),
              'totalDurationMs': 150000,
              'items': <dynamic>[],
            },
          ),
          (
            id: TestIds.attention,
            metrics: {
              'longestSequence': 4,
              'averageSpan': 3.5,
              'accuracy': 72,
              'avgReactionTimeMs': 460,
              'totalDurationMs': 90000,
            },
          ),
        ],
      ),
      (
        at: daysAgo(14),
        note: 'Seed: self-esteem + anxiety',
        tests: [
          (
            id: TestIds.rses,
            metrics: {
              'totalScore': 12,
              'totalDurationMs': 100000,
              'items': <dynamic>[],
            },
          ),
          (
            id: TestIds.gad7,
            metrics: {
              'totalScore': 11,
              'severityBand': gad7Band(11),
              'totalDurationMs': 115000,
              'items': <dynamic>[],
            },
          ),
        ],
      ),
      (
        at: daysAgo(3),
        note: 'Seed: improving',
        tests: [
          (
            id: TestIds.phq9,
            metrics: {
              'totalScore': 11,
              'severityBand': phq9Band(11),
              'totalDurationMs': 125000,
              'items': <dynamic>[],
            },
          ),
          (
            id: TestIds.gad7,
            metrics: {
              'totalScore': 7,
              'severityBand': gad7Band(7),
              'totalDurationMs': 105000,
              'items': <dynamic>[],
            },
          ),
          (
            id: TestIds.pss,
            metrics: {
              'totalScore': 16,
              'severityBand': pssBand(16),
              'totalDurationMs': 135000,
              'items': <dynamic>[],
            },
          ),
          (
            id: TestIds.rses,
            metrics: {
              'totalScore': 18,
              'totalDurationMs': 98000,
              'items': <dynamic>[],
            },
          ),
          (
            id: TestIds.attention,
            metrics: {
              'longestSequence': 5,
              'averageSpan': 4.5,
              'accuracy': 85,
              'avgReactionTimeMs': 420,
              'totalDurationMs': 88000,
            },
          ),
        ],
      ),
    ];

    // Same create path as the kiosk (startSession), then stamp dates + results.
    for (final session in plan) {
      final testIds = session.tests.map((t) => t.id).toList();
      final sessionId = await startSession(
        participantId: participantId,
        physicianId: physicianId,
        clientId: clientId,
        testIds: testIds,
        locale: 'en',
        note: session.note,
      );

      await _db.collection(FirestoreCollections.sessions).doc(sessionId).update({
        'startedAt': Timestamp.fromDate(session.at),
        'completedAt':
            Timestamp.fromDate(session.at.add(const Duration(minutes: 25))),
        'seededForViz': true,
      });

      for (final t in session.tests) {
        await saveTestResult(
          sessionId: sessionId,
          testId: t.id,
          participantId: participantId,
          physicianId: physicianId,
          clientId: clientId,
          metrics: t.metrics,
        );
        await _db
            .collection(FirestoreCollections.sessions)
            .doc(sessionId)
            .collection(FirestoreCollections.results)
            .doc(t.id)
            .update({'collectedAt': Timestamp.fromDate(session.at)});
      }
    }
    return plan.length;
  }

  Stream<List<KioskSession>> watchSessionsForPhysician(String physicianId) {
    return _db
        .collection(FirestoreCollections.sessions)
        .where('physicianId', isEqualTo: physicianId)
        .snapshots()
        .map((snap) => _sortSessionsDesc(
              snap.docs.map((d) => KioskSession.fromMap(d.id, d.data())).toList(),
            ));
  }

  Stream<List<KioskSession>> watchSessionsForParticipant({
    required String clientId,
    required String participantId,
    String? physicianId,
  }) {
    return _db
        .collection(FirestoreCollections.sessions)
        .where('clientId', isEqualTo: clientId)
        .where('participantId', isEqualTo: participantId)
        .snapshots()
        .map((snap) {
      var sessions =
          snap.docs.map((d) => KioskSession.fromMap(d.id, d.data())).toList();
      if (physicianId != null && physicianId.isNotEmpty) {
        sessions =
            sessions.where((session) => session.physicianId == physicianId).toList();
      }
      return _sortSessionsDesc(sessions);
    });
  }

  Future<TestResultRecord?> getResult({
    required String sessionId,
    required String testId,
  }) async {
    final doc = await _db
        .collection(FirestoreCollections.sessions)
        .doc(sessionId)
        .collection(FirestoreCollections.results)
        .doc(testId)
        .get();
    if (!doc.exists) return null;
    return TestResultRecord.fromMap(doc.data()!);
  }

  Future<Map<String, dynamic>?> getMetricsForSessionTest({
    required String sessionId,
    required String testId,
  }) async {
    final result = await getResult(sessionId: sessionId, testId: testId);
    return result?.metrics;
  }

  /// All result docs under a session (may be empty).
  Future<List<TestResultRecord>> listResultsForSession(String sessionId) async {
    final snap = await _db
        .collection(FirestoreCollections.sessions)
        .doc(sessionId)
        .collection(FirestoreCollections.results)
        .get();
    return snap.docs.map((d) {
      final data = d.data();
      data['testId'] ??= d.id;
      return TestResultRecord.fromMap(data);
    }).toList();
  }

  Stream<Set<String>> watchCompletedTestIds(String sessionId) {
    return _db
        .collection(FirestoreCollections.sessions)
        .doc(sessionId)
        .collection(FirestoreCollections.results)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.id).toSet());
  }

  /// Latest metrics for participant + test (any session under this client).
  Future<Map<String, dynamic>?> getLatestMetricsForParticipantTest({
    required String participantId,
    required String clientId,
    required String testId,
  }) async {
    final sessions = await watchSessionsForParticipant(
      clientId: clientId,
      participantId: participantId,
    ).first;

    for (final session in sessions) {
      final metrics = await getMetricsForSessionTest(
        sessionId: session.id,
        testId: testId,
      );
      if (metrics != null) return metrics;
    }
    return null;
  }

  List<KioskSession> _sortSessionsDesc(List<KioskSession> sessions) {
    sessions.sort((a, b) {
      final aMs = a.startedAt?.millisecondsSinceEpoch ?? 0;
      final bMs = b.startedAt?.millisecondsSinceEpoch ?? 0;
      return bMs.compareTo(aMs);
    });
    return sessions;
  }
}
