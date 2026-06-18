import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';

class TestBucketRepository {
  TestBucketRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _bucketsFor(String clientId) {
    return _db
        .collection(FirestoreCollections.clients)
        .doc(clientId)
        .collection(FirestoreCollections.testBuckets);
  }

  Stream<List<TestBucket>> watchByClient(String clientId) {
    return _bucketsFor(clientId).snapshots().map(
      (snap) {
        final buckets = snap.docs
            .map((d) => TestBucket.fromMap(d.id, d.data()))
            .toList();
        buckets.sort((a, b) {
          final order = a.sortOrder.compareTo(b.sortOrder);
          if (order != 0) return order;
          return a.name.compareTo(b.name);
        });
        return buckets;
      },
    );
  }

  Future<String> create({
    required String clientId,
    required String name,
    required List<String> testIds,
    int? sortOrder,
  }) async {
    final normalized = TestIds.normalizeEnabledTestIds(testIds);
    if (normalized.isEmpty) {
      throw ArgumentError('A bucket must include at least one test');
    }
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Bucket name is required');
    }

    final ref = _bucketsFor(clientId).doc();
    await ref.set({
      'clientId': clientId,
      'name': trimmedName,
      'testIds': normalized,
      'sortOrder': sortOrder ?? DateTime.now().millisecondsSinceEpoch,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> update({
    required String clientId,
    required String bucketId,
    required String name,
    required List<String> testIds,
  }) async {
    final normalized = TestIds.normalizeEnabledTestIds(testIds);
    if (normalized.isEmpty) {
      throw ArgumentError('A bucket must include at least one test');
    }
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('Bucket name is required');
    }

    await _bucketsFor(clientId).doc(bucketId).update({
      'name': trimmedName,
      'testIds': normalized,
    });
  }

  Future<void> delete({
    required String clientId,
    required String bucketId,
  }) async {
    await _bucketsFor(clientId).doc(bucketId).delete();
  }
}
