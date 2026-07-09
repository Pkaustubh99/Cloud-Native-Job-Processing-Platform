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
