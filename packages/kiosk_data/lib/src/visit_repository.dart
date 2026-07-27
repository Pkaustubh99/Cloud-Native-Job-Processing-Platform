import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';
import 'mindcheck_repository.dart';
import 'visit_summary_builder.dart';

/// Therapist-marked clinic visits, each carrying a generated summary of the
/// patient's MindCheck activity since the previous visit.
class VisitRepository {
  VisitRepository({
    FirebaseFirestore? firestore,
    MindCheckRepository? mindcheck,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _mindcheck = mindcheck ?? MindCheckRepository(firestore: firestore);

  final FirebaseFirestore _db;
  final MindCheckRepository _mindcheck;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestoreCollections.visits);

  /// Marks a visit for [participant]: fetches their MindCheck activity since the
  /// last visit, builds the emotional summary, and stores it. Returns the new
  /// visit id.
  Future<String> markVisit({
    required Participant participant,
    required String physicianId,
    String note = '',
  }) async {
    final lastVisitDate =
        await _lastVisitDate(participant.id, participant.clientId);

    final allDays =
        await _mindcheck.fetchForParticipant(participant.id);
    // Window = activity strictly after the previous visit (or everything if this
    // is the first visit).
    final windowDays = lastVisitDate == null
        ? allDays
        : allDays.where((d) => d.date.compareTo(lastVisitDate) > 0).toList();

    final summary = VisitSummaryBuilder.build(
      participant: participant,
      days: windowDays,
    );

    final ref = _col.doc();
    await ref.set({
      'clientId': participant.clientId,
      'physicianId': physicianId,
      'participantId': participant.id,
      'note': note.trim(),
      'summaryText': summary.summaryText,
      'windowDays': summary.windowDays,
      'journalCount': summary.journalCount,
      'emaCount': summary.emaCount,
      'questionnaireCount': summary.questionnaireCount,
      'dominantEmotions': summary.dominantEmotions,
      if (summary.positivePercent != null)
        'positivePercent': summary.positivePercent,
      if (summary.moodAvg != null) 'moodAvg': summary.moodAvg,
      'emotionalTone': summary.emotionalTone,
      'visitDate': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// This patient's visits, newest first.
  ///
  /// [clientId] is required and filtered on: Firestore rejects a physician's
  /// query unless it can prove every result belongs to a clinic they may read,
  /// so the query must constrain clientId even though the rule also checks it.
  Stream<List<Visit>> watchForParticipant(
    String participantId,
    String clientId,
  ) {
    return _col
        .where('participantId', isEqualTo: participantId)
        .where('clientId', isEqualTo: clientId)
        .snapshots()
        .map((snap) {
      final list =
          snap.docs.map((d) => Visit.fromMap(d.id, d.data())).toList();
      list.sort((a, b) {
        final at = a.createdAt ?? DateTime(0);
        final bt = b.createdAt ?? DateTime(0);
        return bt.compareTo(at);
      });
      return list;
    });
  }

  /// The date (YYYY-MM-DD) of the patient's most recent visit, or null if none.
  Future<String?> _lastVisitDate(
    String participantId,
    String clientId,
  ) async {
    final snap = await _col
        .where('participantId', isEqualTo: participantId)
        .where('clientId', isEqualTo: clientId)
        .get();
    DateTime? latest;
    for (final d in snap.docs) {
      final ts = d.data()['createdAt'];
      final dt = ts is Timestamp ? ts.toDate() : null;
      if (dt != null && (latest == null || dt.isAfter(latest))) latest = dt;
    }
    if (latest == null) return null;
    return '${latest.year.toString().padLeft(4, '0')}-'
        '${latest.month.toString().padLeft(2, '0')}-'
        '${latest.day.toString().padLeft(2, '0')}';
  }
}
