import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';

/// Simple yes/no counts for a clinic's report feedback.
class ReportFeedbackSummary {
  const ReportFeedbackSummary({required this.useful, required this.notUseful});

  final int useful;
  final int notUseful;

  int get total => useful + notUseful;

  /// Percentage that found the reports useful (0–100), or null if no feedback.
  int? get usefulPercent =>
      total == 0 ? null : ((useful / total) * 100).round();
}

/// Physicians submit one feedback per visit ("was this report useful?"); the
/// admin dashboard reads it back per clinic.
class ReportFeedbackRepository {
  ReportFeedbackRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestoreCollections.reportFeedback);

  /// Records one piece of feedback. clientId must be the physician's own clinic
  /// (the rules enforce this too).
  Future<void> submit({
    required String clientId,
    required String physicianId,
    required String participantId,
    required bool useful,
    String note = '',
  }) async {
    await _col.add({
      'clientId': clientId,
      'physicianId': physicianId,
      'participantId': participantId,
      'useful': useful,
      'note': note.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// All feedback for a clinic, newest first (admin view).
  Stream<List<ReportFeedback>> watchForClient(String clientId) {
    return _col
        .where('clientId', isEqualTo: clientId)
        .snapshots()
        .map((snap) {
      final list =
          snap.docs.map((d) => ReportFeedback.fromMap(d.id, d.data())).toList();
      list.sort((a, b) {
        final at = a.createdAt ?? DateTime(0);
        final bt = b.createdAt ?? DateTime(0);
        return bt.compareTo(at);
      });
      return list;
    });
  }

  /// Rolled-up yes/no counts for a clinic (admin view).
  Stream<ReportFeedbackSummary> watchSummaryForClient(String clientId) {
    return watchForClient(clientId).map((list) {
      var useful = 0;
      var notUseful = 0;
      for (final f in list) {
        if (f.useful) {
          useful++;
        } else {
          notUseful++;
        }
      }
      return ReportFeedbackSummary(useful: useful, notUseful: notUseful);
    });
  }
}
