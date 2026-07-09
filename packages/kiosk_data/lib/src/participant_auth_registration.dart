import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:kiosk_core/kiosk_core.dart';

import 'collections.dart';

/// Creates participant Firebase Auth accounts from the kiosk without Cloud
/// Functions (uses a secondary Firebase App so the physician stays signed in).
class ParticipantAuthRegistration {
  ParticipantAuthRegistration({
    FirebaseFirestore? firestore,
  }) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  /// Creates Auth user with phone as password. Idempotent if authUid already set.
  Future<String> createParticipantAuth({
    required String phoneDigits,
    required String clientId,
    String? existingAuthUid,
  }) async {
    if (existingAuthUid != null && existingAuthUid.isNotEmpty) {
      return existingAuthUid;
    }

    final email = PatientAuth.emailForPhone(phoneDigits);
    final password = phoneDigits;

    final options = Firebase.app().options;
    final appName =
        'participant_registration_${DateTime.now().microsecondsSinceEpoch}';
    FirebaseApp? secondaryApp;

    try {
      secondaryApp = await Firebase.initializeApp(
        name: appName,
        options: options,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;
      await secondaryAuth.signOut();

      await _db.collection(FirestoreCollections.users).doc(uid).set({
        'role': UserRole.patient.firestoreValue,
        'participantId': phoneDigits,
        'clientId': clientId,
        'phone': phoneDigits,
      });

      return uid;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return _linkExistingAuth(
          email: email,
          password: password,
          phoneDigits: phoneDigits,
          clientId: clientId,
        );
      }
      throw Exception(_authErrorMessage(e));
    } finally {
      if (secondaryApp != null) {
        await secondaryApp.delete();
      }
    }
  }

  Future<String> _linkExistingAuth({
    required String email,
    required String password,
    required String phoneDigits,
    required String clientId,
  }) async {
    final options = Firebase.app().options;
    final appName =
        'participant_link_${DateTime.now().microsecondsSinceEpoch}';
    FirebaseApp? secondaryApp;

    try {
      secondaryApp = await Firebase.initializeApp(
        name: appName,
        options: options,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      final credential = await secondaryAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = credential.user!.uid;
      await secondaryAuth.signOut();

      await _db.collection(FirestoreCollections.users).doc(uid).set({
        'role': UserRole.patient.firestoreValue,
        'participantId': phoneDigits,
        'clientId': clientId,
        'phone': phoneDigits,
      });

      return uid;
    } on FirebaseAuthException catch (e) {
      throw Exception(_authErrorMessage(e));
    } finally {
      if (secondaryApp != null) {
        await secondaryApp.delete();
      }
    }
  }

  /// Resets participant password to their phone number (physician dashboard).
  Future<void> resetPasswordToPhone(String phoneDigits) async {
    final email = PatientAuth.emailForPhone(phoneDigits);
    final password = phoneDigits;

    final options = Firebase.app().options;
    final appName = 'participant_reset_${DateTime.now().microsecondsSinceEpoch}';
    FirebaseApp? secondaryApp;

    try {
      secondaryApp = await Firebase.initializeApp(
        name: appName,
        options: options,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);

      await secondaryAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = secondaryAuth.currentUser!;
      await user.updatePassword(password);
      await secondaryAuth.signOut();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('No login account found for this participant.');
      }
      if (e.code == 'wrong-password') {
        throw Exception(
          'Password was changed. Contact admin to reset manually.',
        );
      }
      throw Exception(_authErrorMessage(e));
    } finally {
      if (secondaryApp != null) {
        await secondaryApp.delete();
      }
    }
  }

  String _authErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Invalid participant login email.';
      case 'weak-password':
        return 'Phone number is too short for a password (min 6 digits).';
      case 'operation-not-allowed':
        return 'Email/password sign-in is disabled in Firebase Console.';
      default:
        return e.message ?? 'Could not create participant account (${e.code}).';
    }
  }
}
