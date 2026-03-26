import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../features/auth/login_page.dart';
import '../features/pets/feed_page.dart'; // ✅ Import the FeedPage directly

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF121212), // Match your dark theme
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            ),
          );
        }

        final user = snap.data;

        // Not logged in
        if (user == null) {
          return const LoginPage();
        }

        // ✅ Logged in → Show Feed directly, no Nav Bar needed!
        return const FeedPage();
      },
    );
  }
}
