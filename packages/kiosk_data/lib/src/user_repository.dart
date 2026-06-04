import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';

class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Future<UserProfile?> getProfile(String uid) async {
    final doc = await _db.collection(FirestoreCollections.users).doc(uid).get();
    if (!doc.exists) return null;
    return UserProfile.fromMap(uid, doc.data()!);
  }

  Stream<UserProfile?> watchProfile(String uid) {
    return _db.collection(FirestoreCollections.users).doc(uid).snapshots().map(
      (snap) {
        if (!snap.exists) return null;
        return UserProfile.fromMap(uid, snap.data()!);
      },
    );
  }
}
