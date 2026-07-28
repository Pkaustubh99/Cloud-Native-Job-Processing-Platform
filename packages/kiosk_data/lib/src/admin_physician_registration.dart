import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';

/// Creates physician Auth + Firestore records from the admin app without
/// Cloud Functions (uses a secondary Firebase App so the admin stays signed in).
class AdminPhysicianRegistration {
  AdminPhysicianRegistration({
    FirebaseFirestore? firestore,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Future<String> createPhysicianAccount({
    required String clientId,
    required String email,
    required String displayName,
    required String temporaryPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || displayName.trim().isEmpty) {
      throw ArgumentError('Email and display name are required.');
    }
    if (temporaryPassword.length < 6) {
      throw ArgumentError('Password must be at least 6 characters.');
    }

    final options = Firebase.app().options;
    final appName = 'physician_registration_${DateTime.now().microsecondsSinceEpoch}';
    FirebaseApp? secondaryApp;

    try {
      secondaryApp = await Firebase.initializeApp(
        name: appName,
        options: options,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: temporaryPassword,
      );

      final uid = credential.user!.uid;
      await credential.user!.updateDisplayName(displayName.trim());
      await secondaryAuth.signOut();

      final physicianRef = _db.collection(FirestoreCollections.physicians).doc();
      final defaultVisibility = {
        for (final key in MetricRegistry.allKeys()) key: true,
      };

      await physicianRef.set({
        'clientId': clientId,
        'email': normalizedEmail,
        'displayName': displayName.trim(),
        'authUid': uid,
        'enabledTestIds': List<String>.from(TestIds.defaultForSessions),
        'metricVisibility': defaultVisibility,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await _db.collection(FirestoreCollections.users).doc(uid).set({
        'role': UserRole.physician.firestoreValue,
        'physicianId': physicianRef.id,
        'clientId': clientId,
        'email': normalizedEmail,
      });

      return physicianRef.id;
    } on FirebaseAuthException catch (e) {
      throw Exception(_authErrorMessage(e));
    } finally {
      if (secondaryApp != null) {
        await secondaryApp.delete();
      }
    }
  }

  String _authErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'That email is already registered.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'weak-password':
        return 'Password is too weak (minimum 6 characters).';
      default:
        return e.message ?? 'Could not create account (${e.code}).';
    }
  }
}
