import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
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
        'mustResetPassword': true,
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
        'mustResetPassword': true,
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
  /// Also sets mustResetPassword so MindCheck forces a change on next login.
  ///
  /// Uses a Cloud Function (Admin SDK) so this works even after the patient
  /// has already changed their password on first MindCheck login.
  Future<void> resetPasswordToPhone(String phoneDigits) async {
    try {
      final callable = FirebaseFunctions.instance.httpsCallable(
        'resetParticipantPassword',
      );
      await callable.call(<String, dynamic>{
        'participantId': phoneDigits,
      });
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'not-found' || e.code == 'unavailable') {
        throw Exception(
          'Password reset service is not deployed yet. '
          'Upgrade the Firebase project to Blaze and run: '
          'firebase deploy --only functions',
        );
      }
      throw Exception(e.message ?? 'Could not reset password (${e.code}).');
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
