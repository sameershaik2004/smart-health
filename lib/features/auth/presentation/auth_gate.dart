import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../screens/profile_setup_screen.dart';
import '../../../screens/welcome_screen.dart';
import '../../profile/data/profile_repository.dart';
import '../../home/presentation/home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        if (authSnapshot.hasError) {
          return const _StartupErrorScreen();
        }

        final user = authSnapshot.data;

        if (user == null) {
          return const WelcomeScreen();
        }

        return _SignedInDestination(key: ValueKey(user.uid), user: user);
      },
    );
  }
}

class _SignedInDestination extends StatelessWidget {
  const _SignedInDestination({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>?>(
      stream: ProfileRepository().watchProfile(user.uid),
      builder: (context, profileSnapshot) {
        if (profileSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        if (profileSnapshot.hasError) {
          return const _StartupErrorScreen();
        }

        final profile = profileSnapshot.data;
        final onboardingComplete = profile?['onboardingComplete'] == true;

        if (!onboardingComplete) {
          return ProfileSetupScreen(user: user);
        }

        return HomeScreen(
          user: user,
          profile: profile ?? const <String, dynamic>{},
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0A0E13),
      body: Center(child: CircularProgressIndicator(color: Color(0xFF40E6C2))),
    );
  }
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E13),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Could not load your account.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFF5F7FA),
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
