import 'dart:math';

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

  /// Ambiguous glyphs (O/0, I/1) are excluded so a code survives being read
  /// aloud or copied off a screen.
  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  /// Creates the clinic and its join code. Returns (clientId, joinCode).
  ///
  /// The code is written to clinicJoinCodes/{code} as well as onto the client,
  /// because security rules resolve a code to a clinic without the therapist
  /// being able to read the clients collection.
  Future<({String id, String joinCode})> create({required String name}) async {
    final ref = _db.collection(FirestoreCollections.clients).doc();
    final code = await _allocateCode(name);

    await ref.set({
      'name': name,
      'joinCode': code,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await _db
        .collection(FirestoreCollections.clinicJoinCodes)
        .doc(code)
        .set({'clientId': ref.id, 'createdAt': FieldValue.serverTimestamp()});

    return (id: ref.id, joinCode: code);
  }

  /// Replaces a clinic's join code, invalidating the old one. Use when a code
  /// has been shared too widely.
  Future<String> regenerateJoinCode({
    required String clientId,
    required String clinicName,
    String? previousCode,
  }) async {
    final code = await _allocateCode(clinicName);
    await _db
        .collection(FirestoreCollections.clinicJoinCodes)
        .doc(code)
        .set({'clientId': clientId, 'createdAt': FieldValue.serverTimestamp()});
    await _db
        .collection(FirestoreCollections.clients)
        .doc(clientId)
        .update({'joinCode': code});

    if (previousCode != null && previousCode.isNotEmpty) {
      await _db
          .collection(FirestoreCollections.clinicJoinCodes)
          .doc(previousCode)
          .delete()
          .catchError((_) {});
    }
    return code;
  }

  /// `GSVM-4K2P`, retrying on the unlikely collision.
  Future<String> _allocateCode(String clinicName) async {
    final rand = Random.secure();
    final prefix = clinicName
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), '')
        .padRight(1, 'X');
    for (var attempt = 0; attempt < 5; attempt++) {
      final suffix = List.generate(
        4,
        (_) => _alphabet[rand.nextInt(_alphabet.length)],
      ).join();
      final code =
          '${prefix.substring(0, min(4, prefix.length))}-$suffix';
      final existing = await _db
          .collection(FirestoreCollections.clinicJoinCodes)
          .doc(code)
          .get();
      if (!existing.exists) return code;
    }
    throw Exception('Could not allocate a join code. Try again.');
  }
}
