import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';

class ParticipantRepository {
  ParticipantRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Register a participant for a client (admin or physician dashboard only).
  Future<void> createParticipant({
    required String participantId,
    required String clientId,
  }) async {
    final ref = _db.collection(FirestoreCollections.participants).doc(participantId);
    final existing = await ref.get();
    if (existing.exists) {
      final existingClient = existing.data()?['clientId'] as String?;
      if (existingClient != null && existingClient != clientId) {
        throw StateError(
          'Participant ID already registered under another organization.',
        );
      }
      throw StateError('Participant ID already exists.');
    }
    await ref.set({
      'clientId': clientId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Kiosk: participant must exist and belong to the physician's client.
  Future<void> requireRegisteredParticipant({
    required String participantId,
    required String clientId,
  }) async {
    final ref = _db.collection(FirestoreCollections.participants).doc(participantId);
    final existing = await ref.get();
    if (!existing.exists) {
      throw StateError(
        'Participant ID is not registered. '
        'Add this ID from the physician or admin dashboard first.',
      );
    }
    final data = existing.data()!;
    if (data['clientId'] != clientId) {
      throw StateError('Participant ID is not valid for this organization.');
    }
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
            ..sort((a, b) => a.id.compareTo(b.id)),
        );
  }

  Stream<List<Participant>> watchAll() {
    return _db.collection(FirestoreCollections.participants).snapshots().map(
      (snap) => snap.docs
          .map((d) => Participant.fromMap(d.id, d.data()))
          .toList()
        ..sort((a, b) => a.id.compareTo(b.id)),
    );
  }
}
