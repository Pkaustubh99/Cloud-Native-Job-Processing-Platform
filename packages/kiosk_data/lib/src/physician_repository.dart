import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'admin_physician_registration.dart';
import 'collections.dart';

class PhysicianRepository {
  PhysicianRepository({
    FirebaseFirestore? firestore,
    AdminPhysicianRegistration? registration,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _registration = registration ?? AdminPhysicianRegistration();

  final FirebaseFirestore _db;
  final AdminPhysicianRegistration _registration;

  Stream<List<Physician>> watchByClient(String clientId) {
    return _db
        .collection(FirestoreCollections.physicians)
        .where('clientId', isEqualTo: clientId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => Physician.fromMap(d.id, d.data()))
              .toList()
            ..sort((a, b) => a.displayName.compareTo(b.displayName)),
        );
  }

  Future<Physician?> getById(String physicianId) async {
    final doc =
        await _db.collection(FirestoreCollections.physicians).doc(physicianId).get();
    if (!doc.exists) return null;
    return Physician.fromMap(doc.id, doc.data()!);
  }

  /// Bypasses local Firestore cache — used before starting a kiosk session.
  Future<Physician?> getByIdFromServer(String physicianId) async {
    final doc = await _db
        .collection(FirestoreCollections.physicians)
        .doc(physicianId)
        .get(const GetOptions(source: Source.server));
    if (!doc.exists) return null;
    return Physician.fromMap(doc.id, doc.data()!);
  }

  /// Loads physician via `users/{uid}.physicianId` (works with security rules).
  Future<Physician?> getByAuthUid(String uid) async {
    final userDoc =
        await _db.collection(FirestoreCollections.users).doc(uid).get();
    if (!userDoc.exists) return null;

    final userData = userDoc.data()!;
    if (userData['role'] != 'physician') return null;

    final physicianId = userData['physicianId'] as String?;
    if (physicianId == null || physicianId.isEmpty) return null;

    return getById(physicianId);
  }

  /// Live physician profile (enabled tests, visibility) for kiosk / dashboards.
  ///
  /// Watches users/{uid} rather than reading it once: during invite
  /// self-registration the account exists a beat before its documents do, and a
  /// one-shot read there would close the stream on a missing doc and strand the
  /// clinician on "no clinic linked" until a manual page reload.
  ///
  /// Once a physicianId resolves this stays subscribed to that physician
  /// document. A later change to users/{uid}.physicianId is not picked up
  /// without re-authenticating, which matches how the field is used.
  Stream<Physician?> watchByAuthUid(String uid) {
    return _db
        .collection(FirestoreCollections.users)
        .doc(uid)
        .snapshots()
        .asyncExpand((userDoc) {
      if (!userDoc.exists) return Stream<Physician?>.value(null);

      final userData = userDoc.data()!;
      if (userData['role'] != 'physician') {
        return Stream<Physician?>.value(null);
      }

      final physicianId = userData['physicianId'] as String?;
      if (physicianId == null || physicianId.isEmpty) {
        return Stream<Physician?>.value(null);
      }

      return watchById(physicianId);
    });
  }

  Stream<Physician?> watchById(String physicianId) {
    return _db
        .collection(FirestoreCollections.physicians)
        .doc(physicianId)
        .snapshots()
        .map(
          (snap) => snap.exists
              ? Physician.fromMap(snap.id, snap.data()!)
              : null,
        );
  }

  /// Authoritative enabled-test list for kiosk sessions (server only).
  Future<List<String>> fetchEnabledTestIdsFromServer(String physicianId) async {
    final doc = await _db
        .collection(FirestoreCollections.physicians)
        .doc(physicianId)
        .get(const GetOptions(source: Source.server));
    if (!doc.exists) {
      throw StateError('Physician profile not found.');
    }
    return TestIds.kioskEnabledTestIdsFromPhysicianData(doc.data()!);
  }

  Future<void> updateEnabledTests({
    required String physicianId,
    required List<String> testIds,
  }) {
    final normalized = TestIds.normalizeEnabledTestIds(testIds);
    final ref =
        _db.collection(FirestoreCollections.physicians).doc(physicianId);
    return ref.set({
      'enabledTestIds': normalized,
      'enabledTests': FieldValue.delete(),
    }, SetOptions(merge: true));
  }

  Future<void> updateMetricVisibility({
    required String physicianId,
    required Map<String, bool> visibility,
  }) {
    return _db.collection(FirestoreCollections.physicians).doc(physicianId).update({
      'metricVisibility': visibility,
    });
  }

  /// Creates Auth user + Firestore profile from the admin dashboard (no Cloud Functions).
  Future<String> createPhysicianAccount({
    required String clientId,
    required String email,
    required String displayName,
    required String temporaryPassword,
  }) {
    return _registration.createPhysicianAccount(
      clientId: clientId,
      email: email,
      displayName: displayName,
      temporaryPassword: temporaryPassword,
    );
  }
}
