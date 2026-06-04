import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

import 'screens/login_screen.dart';
import 'screens/session_flow_screen.dart';

class KioskRoot extends StatefulWidget {
  const KioskRoot({super.key});

  @override
  State<KioskRoot> createState() => _KioskRootState();
}

class _KioskRootState extends State<KioskRoot> {
  final _auth = AuthRepository();
  final _physicians = PhysicianRepository();

  Future<Physician?>? _physicianFuture;
  String? _loadedUid;

  void _loadPhysician(String uid) {
    if (_loadedUid == uid) return;
    _loadedUid = uid;
    _physicianFuture = _physicians.getByAuthUid(uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _auth.authStateChanges(),
      builder: (context, snap) {
        final user = snap.data;
        if (user == null) {
          _loadedUid = null;
          _physicianFuture = null;
          return LoginScreen(onSignIn: _auth.signIn);
        }

        _loadPhysician(user.uid);

        return FutureBuilder<Physician?>(
          future: _physicianFuture,
          builder: (context, physSnap) {
            if (physSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (physSnap.hasError) {
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: _auth.signOut,
                    child: Text('Error: ${physSnap.error} — sign out'),
                  ),
                ),
              );
            }

            final physician = physSnap.data;
            if (physician == null) {
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: _auth.signOut,
                    child: const Text('No physician profile — sign out'),
                  ),
                ),
              );
            }

            return SessionFlowScreen(
              physician: physician,
              onSignOut: _auth.signOut,
            );
          },
        );
      },
    );
  }
}
