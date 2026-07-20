import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

import 'screens/login_screen.dart';
import 'screens/physician_dashboard_screen.dart';
import 'screens/register_screen.dart';

class PhysicianRoot extends StatefulWidget {
  const PhysicianRoot({super.key});

  @override
  State<PhysicianRoot> createState() => _PhysicianRootState();
}

class _PhysicianRootState extends State<PhysicianRoot> {
  final _auth = AuthRepository();
  final _physicians = PhysicianRepository();
  var _showRegister = false;

  @override
  Widget build(BuildContext context) {
    final auth = _auth;
    final physicians = _physicians;

    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, authSnap) {
        final user = authSnap.data;
        if (user == null) {
          if (_showRegister) {
            return RegisterScreen(
              onBackToSignIn: () => setState(() => _showRegister = false),
            );
          }
          return LoginScreen(
            onSignIn: auth.signIn,
            onRegister: () => setState(() => _showRegister = true),
          );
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
                          'This account has no clinic linked to it. Ask your '
                          'clinic for an invite code and register with it, or '
                          'have an administrator add you.',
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
