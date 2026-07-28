import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';

/// Raised when self-registration cannot complete. Carries a message that is
/// safe to show a clinician verbatim.
class RegistrationException implements Exception {
  RegistrationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Self-service physician registration using the clinic's join code.
///
/// The clinic is resolved from the code, never from anything the therapist
/// types: clientId grants read access to a clinic's whole patient roster, so a
/// self-asserted one would let anyone who can sign up read any clinic. Rules
/// enforce the same binding server-side; this must not be the only check.
///
/// Runs on the primary Firebase app: creating the account signs the physician
/// in, and they must be signed in to look up the clinic and write their own
/// documents.
class PhysicianSelfRegistration {
  PhysicianSelfRegistration({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  /// Normalises entered codes so " gsvm-4k2p " matches "GSVM-4K2P".
  static String normalizeCode(String raw) => raw.trim().toUpperCase();

  /// Creates the account and both Firestore documents. Returns the new
  /// physician document id.
  Future<String> register({
    required String joinCode,
    required String email,
    required String displayName,
    required String password,
  }) async {
    final code = normalizeCode(joinCode);
    final normalizedEmail = email.trim().toLowerCase();
    final name = displayName.trim();

    if (code.isEmpty) {
      throw RegistrationException('Enter the join code for your clinic.');
    }
    if (normalizedEmail.isEmpty || name.isEmpty) {
      throw RegistrationException('Email and name are required.');
    }
    if (password.length < 6) {
      throw RegistrationException('Password must be at least 6 characters.');
    }

    final UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw RegistrationException(_authErrorMessage(e));
    }

    final user = credential.user!;
    final uid = user.uid;

    try {
      // Resolving the code needs an authenticated session, so it happens after
      // account creation. Any failure below deletes the account again so the
      // clinician can retry with the same email.
      final clientId = await _resolveJoinCode(code);

      await user.updateDisplayName(name);

      final physicianRef =
          _db.collection(FirestoreCollections.physicians).doc();
      await physicianRef.set({
        'clientId': clientId,
        'email': normalizedEmail,
        'displayName': name,
        'authUid': uid,
        'enabledTestIds': List<String>.from(TestIds.defaultForSessions),
        'joinCode': code,
        'metricVisibility': {
          for (final key in MetricRegistry.allKeys()) key: true,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _db.collection(FirestoreCollections.users).doc(uid).set({
        'role': UserRole.physician.firestoreValue,
        'physicianId': physicianRef.id,
        'clientId': clientId,
        'email': normalizedEmail,
      });

      return physicianRef.id;
    } catch (e) {
      await _rollback(user);
      if (e is RegistrationException) rethrow;
      throw RegistrationException('Registration failed: $e');
    }
  }

  /// Looks the code up by exact document id. Rules permit `get` but not
  /// `list`, so codes cannot be discovered by browsing.
  Future<String> _resolveJoinCode(String code) async {
    final doc = await _db
        .collection(FirestoreCollections.clinicJoinCodes)
        .doc(code)
        .get();
    final clientId = doc.data()?['clientId'];
    if (!doc.exists || clientId is! String || clientId.isEmpty) {
      throw RegistrationException(
        'That code was not recognised. Check it with your clinic administrator.',
      );
    }
    return clientId;
  }

  /// Best-effort cleanup. If deletion fails the account is left with no
  /// physician document, which the app already handles by refusing entry.
  Future<void> _rollback(User user) async {
    try {
      await user.delete();
    } catch (_) {
      try {
        await _auth.signOut();
      } catch (_) {}
    }
  }

  String _authErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'That email is already registered. Try signing in instead.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'weak-password':
        return 'Password is too weak (minimum 6 characters).';
      case 'operation-not-allowed':
        return 'Email/password sign-in is disabled in Firebase Console.';
      default:
        return e.message ?? 'Could not create account (${e.code}).';
    }
  }
}
