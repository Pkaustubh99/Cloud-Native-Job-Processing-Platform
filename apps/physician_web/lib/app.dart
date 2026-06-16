import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

import 'screens/login_screen.dart';
import 'screens/physician_dashboard_screen.dart';

class PhysicianRoot extends StatelessWidget {
  const PhysicianRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthRepository();
    final physicians = PhysicianRepository();

    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, authSnap) {
        final user = authSnap.data;
        if (user == null) {
          return LoginScreen(onSignIn: auth.signIn);
        }

        return StreamBuilder<Physician?>(
          stream: physicians.watchByAuthUid(user.uid),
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
                          onPressed: auth.signOut,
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
                          onPressed: auth.signOut,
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
              onSignOut: auth.signOut,
              onUpdateTests: (ids) => physicians.updateEnabledTests(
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
