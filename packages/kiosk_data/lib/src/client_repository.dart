import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';

class ClientRepository {
  ClientRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Stream<List<Client>> watchAll() {
    return _db.collection(FirestoreCollections.clients).snapshots().map(
      (snap) => snap.docs
          .map((d) => Client.fromMap(d.id, d.data()))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name)),
    );
  }

  Future<String> create({required String name}) async {
    final ref = _db.collection(FirestoreCollections.clients).doc();
    await ref.set({
      'name': name,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }
}
