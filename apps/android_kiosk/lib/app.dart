import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kiosk_data/kiosk_data.dart';

import 'screens/login_screen.dart';
import 'screens/session_flow_screen.dart';

class KioskRoot extends StatelessWidget {
  const KioskRoot({super.key});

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

        return StreamBuilder(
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
                  child: TextButton(
                    onPressed: auth.signOut,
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
                    onPressed: auth.signOut,
                    child: const Text('No physician profile — sign out'),
                  ),
                ),
              );
            }

            return SessionFlowScreen(
              physician: physician,
              onSignOut: auth.signOut,
            );
          },
        );
      },
    );
  }
}
