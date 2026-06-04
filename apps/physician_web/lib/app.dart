import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

import 'screens/login_screen.dart';
import 'screens/physician_dashboard_screen.dart';

class PhysicianRoot extends StatefulWidget {
  const PhysicianRoot({super.key});

  @override
  State<PhysicianRoot> createState() => _PhysicianRootState();
}

class _PhysicianRootState extends State<PhysicianRoot> {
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
      builder: (context, authSnap) {
        final user = authSnap.data;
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
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load physician profile'),
                        const SizedBox(height: 8),
                        Text(
                          '${physSnap.error}',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: _auth.signOut,
                          child: const Text('Sign out'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            final physician = physSnap.data;
            if (physician == null) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'No physician profile linked to this account.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Auth UID:\n${user.uid}',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Create Firestore documents per '
                          'scripts/create_physician_manual.md\n'
                          '(physicians.authUid must match this UID).',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: _auth.signOut,
                          child: const Text('Sign out'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return PhysicianDashboardScreen(
              physician: physician,
              onSignOut: _auth.signOut,
              onUpdateTests: (ids) => _physicians.updateEnabledTests(
                physicianId: physician.id,
                testIds: ids,
              ),
            );
          },
        );
      },
    );
  }
}
