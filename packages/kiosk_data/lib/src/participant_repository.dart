import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';

class ParticipantRepository {
  ParticipantRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Register a participant for a client (manual dashboard flow).
  Future<void> createParticipant({
    required String participantId,
    required String clientId,
    String displayName = '',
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
      'displayName': displayName.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Kiosk: create participant on first use, or validate existing client.
  Future<Participant> ensureParticipant({
    required String participantId,
    required String clientId,
  }) async {
    final ref = _db.collection(FirestoreCollections.participants).doc(participantId);
    final existing = await ref.get();
    if (!existing.exists) {
      await ref.set({
        'clientId': clientId,
        'displayName': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return Participant(id: participantId, clientId: clientId);
    }

    final data = existing.data()!;
    if (data['clientId'] != clientId) {
      throw StateError('Participant ID is not valid for this organization.');
    }
    return Participant.fromMap(participantId, data);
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

  static int _compareParticipants(Participant a, Participant b) {
    final byLabel = a.label.toLowerCase().compareTo(b.label.toLowerCase());
    if (byLabel != 0) return byLabel;
    return a.id.compareTo(b.id);
  }
}
