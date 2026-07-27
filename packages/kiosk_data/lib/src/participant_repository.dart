import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';
import 'participant_auth_registration.dart';

class ParticipantRepository {
  ParticipantRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Future<Participant?> getById(String participantId) async {
    final normalizedId = ParticipantId.normalize(participantId);
    final doc = await _db
        .collection(FirestoreCollections.participants)
        .doc(normalizedId)
        .get();
    if (!doc.exists) return null;
    return Participant.fromMap(doc.id, doc.data()!);
  }

  Future<Participant?> getByIdFromServer(String participantId) async {
    final normalizedId = ParticipantId.normalize(participantId);
    final doc = await _db
        .collection(FirestoreCollections.participants)
        .doc(normalizedId)
        .get(const GetOptions(source: Source.server));
    if (!doc.exists) return null;
    return Participant.fromMap(doc.id, doc.data()!);
  }

  /// Records general and research consent (first-time kiosk flow).
  Future<void> recordConsent({
    required String participantId,
    required String clientId,
    required bool generalAccepted,
    required bool researchAccepted,
  }) async {
    final normalizedId = ParticipantId.normalize(participantId);
    final ref = _db.collection(FirestoreCollections.participants).doc(normalizedId);
    final existing = await ref.get();

    final generalConsent = {
      'accepted': generalAccepted,
      'version': ConsentConstants.generalConsentVersion,
      'recordedAt': FieldValue.serverTimestamp(),
    };
    final researchConsent = {
      'accepted': researchAccepted,
      'version': ConsentConstants.researchConsentVersion,
      'recordedAt': FieldValue.serverTimestamp(),
    };

    if (!existing.exists) {
      await ref.set({
        'clientId': clientId,
        'phone': normalizedId,
        'generalConsent': generalConsent,
        'researchConsent': researchConsent,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    final data = existing.data()!;
    if (data['clientId'] != clientId) {
      throw StateError('Participant ID is not valid for this organization.');
    }

    final updates = <String, dynamic>{};
    if (data['generalConsent'] == null) {
      updates['generalConsent'] = generalConsent;
    }
    if (data['researchConsent'] == null) {
      updates['researchConsent'] = researchConsent;
    }
    if (data['phone'] == null || (data['phone'] as String).trim().isEmpty) {
      updates['phone'] = normalizedId;
    }
    if (updates.isNotEmpty) {
      await ref.update(updates);
    }
  }

  /// Full registration after consent: profile + Firebase Auth.
  Future<Participant> registerParticipant({
    required String participantId,
    required String clientId,
    required String name,
    required int age,
    required String gender,
  }) async {
    final normalizedId = ParticipantId.normalize(participantId);
    if (!ParticipantId.isValid(normalizedId)) {
      throw ArgumentError('Enter a valid phone number (10–15 digits).');
    }

    final ref = _db.collection(FirestoreCollections.participants).doc(normalizedId);
    final existing = await ref.get();
    if (existing.exists) {
      final data = existing.data()!;
      if (data['clientId'] != clientId) {
        throw StateError(
          'Participant ID already registered under another organization.',
        );
      }
      if (data['registeredAt'] != null) {
        throw StateError('Participant is already registered.');
      }
    }

    final authRegistration = ParticipantAuthRegistration();
    final existingAuthUid = existing.data()?['authUid'] as String?;
    final authUid = await authRegistration.createParticipantAuth(
      phoneDigits: normalizedId,
      clientId: clientId,
      existingAuthUid: existingAuthUid,
    );

    final payload = {
      'clientId': clientId,
      'phone': normalizedId,
      'name': name.trim(),
      'displayName': name.trim(),
      'age': age,
      'gender': gender.trim(),
      'authUid': authUid,
      'registeredAt': FieldValue.serverTimestamp(),
      if (!existing.exists) 'createdAt': FieldValue.serverTimestamp(),
    };

    if (existing.exists) {
      await ref.update(payload);
    } else {
      await ref.set(payload);
    }

    final updated = await ref.get();
    return Participant.fromMap(normalizedId, updated.data()!);
  }

  Future<void> optOutOfResearch({
    required String participantId,
    required String clientId,
  }) async {
    final ref = _db.collection(FirestoreCollections.participants).doc(participantId);
    final existing = await ref.get();
    if (!existing.exists) {
      throw StateError('Participant not found.');
    }
    if (existing.data()?['clientId'] != clientId) {
      throw StateError('Participant is not in your organization.');
    }

    await ref.update({
      'researchConsent.accepted': false,
      'researchConsent.optedOutAt': FieldValue.serverTimestamp(),
    });
  }

  /// Sets the per-patient assessment. An empty [testIds] clears it, so the
  /// patient falls back to the physician's default template.
  Future<void> setAssignedTests({
    required String participantId,
    required String clientId,
    required List<String> testIds,
  }) async {
    final ref =
        _db.collection(FirestoreCollections.participants).doc(participantId);
    final existing = await ref.get();
    if (!existing.exists) {
      throw StateError('Participant not found.');
    }
    if (existing.data()?['clientId'] != clientId) {
      throw StateError('Participant is not in your organization.');
    }
    await ref.update({'assignedTestIds': testIds});
  }

  /// Records the patient's treatment outcome — the supervised label the model
  /// trains on. [outcome] is [Participant.outcomeResponder],
  /// [Participant.outcomeNonResponder], or '' to clear it back to "not known".
  Future<void> setTreatmentOutcome({
    required String participantId,
    required String clientId,
    required String outcome,
  }) async {
    final ref =
        _db.collection(FirestoreCollections.participants).doc(participantId);
    final existing = await ref.get();
    if (!existing.exists) {
      throw StateError('Participant not found.');
    }
    if (existing.data()?['clientId'] != clientId) {
      throw StateError('Participant is not in your organization.');
    }
    await ref.update({
      'treatmentOutcome': outcome,
      'outcomeRecordedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> resetParticipantPassword({
    required String participantId,
    required String clientId,
  }) async {
    final ref = _db.collection(FirestoreCollections.participants).doc(participantId);
    final existing = await ref.get();
    if (!existing.exists) {
      throw StateError('Participant not found.');
    }
    if (existing.data()?['clientId'] != clientId) {
      throw StateError('Participant is not in your organization.');
    }

    final authRegistration = ParticipantAuthRegistration();
    await authRegistration.resetPasswordToPhone(participantId);
  }

  Future<void> updateDisplayName({
    required String participantId,
    required String clientId,
    required String displayName,
  }) async {
    final ref = _db.collection(FirestoreCollections.participants).doc(participantId);
    final existing = await ref.get();
    if (!existing.exists) {
      throw StateError('Participant not found.');
    }
    if (existing.data()?['clientId'] != clientId) {
      throw StateError('Participant is not in your organization.');
    }
    await ref.update({'displayName': displayName.trim()});
  }

  Future<void> deleteParticipant({
    required String participantId,
    required String clientId,
  }) async {
    final ref = _db.collection(FirestoreCollections.participants).doc(participantId);
    final existing = await ref.get();
    if (!existing.exists) {
      throw StateError('Participant not found.');
    }
    if (existing.data()?['clientId'] != clientId) {
      throw StateError('Participant is not in your organization.');
    }
    await ref.delete();
  }

  Stream<List<Participant>> watchByClient(String clientId) {
    return _db
        .collection(FirestoreCollections.participants)
        .where('clientId', isEqualTo: clientId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => Participant.fromMap(d.id, d.data()))
              .toList()
            ..sort(_compareParticipants),
        );
  }

  Stream<List<Participant>> watchAll() {
    return _db.collection(FirestoreCollections.participants).snapshots().map(
      (snap) => snap.docs
          .map((d) => Participant.fromMap(d.id, d.data()))
          .toList()
        ..sort(_compareParticipants),
    );
  }

  static List<Participant> filterByQuery(
    List<Participant> participants,
    String query,
  ) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return participants;
    return participants
        .where(
          (p) =>
              p.id.contains(q) ||
              p.name.toLowerCase().contains(q) ||
              p.displayName.toLowerCase().contains(q) ||
              p.label.toLowerCase().contains(q),
        )
        .toList();
  }

  static int _compareParticipants(Participant a, Participant b) {
    final byLabel = a.label.toLowerCase().compareTo(b.label.toLowerCase());
    if (byLabel != 0) return byLabel;
    return a.id.compareTo(b.id);
  }
}
