import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

import 'screens/admin_home_screen.dart';
import 'screens/login_screen.dart';

class AdminRoot extends StatelessWidget {
  const AdminRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthRepository();
    final users = UserRepository();

    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, authSnap) {
        final user = authSnap.data;
        if (user == null) {
          return LoginScreen(onSignIn: auth.signIn);
        }
        return StreamBuilder<UserProfile?>(
          stream: users.watchProfile(user.uid),
          builder: (context, profileSnap) {
            if (profileSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final profile = profileSnap.data;
            if (profile == null || !profile.isAdmin) {
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        profile == null
                            ? 'No admin profile in Firestore.'
                            : 'This account is not an admin.',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create users/${user.uid} with role: admin\n'
                        '(see scripts/seed_admin.md)',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => auth.signOut(),
                        child: const Text('Sign out'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return AdminHomeScreen(
              onSignOut: auth.signOut,
            );
          },
        );
      },
    );
  }
}
