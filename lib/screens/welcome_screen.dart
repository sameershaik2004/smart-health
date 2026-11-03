import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../features/auth/data/auth_repository.dart';

const _background = Color(0xFF0A0E13);
const _surface = Color(0xFF131A22);
const _mint = Color(0xFF40E6C2);
const _text = Color(0xFFF5F7FA);
const _muted = Color(0xFFA7B0BC);

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _authRepository = AuthRepository();

  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _continueWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authRepository.signInWithGoogle();
      // AuthGate observes the sign-in and opens the appropriate next screen.
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = error.message ?? 'Sign-in failed. Please try again.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage =
          'Google sign-in did not complete. Check your connection and try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.monitor_heart_rounded,
                    color: _mint,
                    size: 31,
                  ),
                  SizedBox(width: 9),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'SMART',
                          style: TextStyle(color: _text),
                        ),
                        TextSpan(
                          text: 'HEALTH',
                          style: TextStyle(color: _mint),
                        ),
                      ],
                    ),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: Container(
                  width: 154,
                  height: 154,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _surface,
                    border: Border.all(
                      color: _mint.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _mint.withValues(alpha: 0.12),
                        blurRadius: 42,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.monitor_heart_rounded,
                    color: _mint,
                    size: 86,
                  ),
                ),
              ),
              const SizedBox(height: 38),
              const Text(
                'Build strength.',
                style: TextStyle(
                  color: _text,
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const Text(
                'At your pace.',
                style: TextStyle(
                  color: _mint,
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Training, nutrition, and progress—personalized around you.',
                style: TextStyle(
                  color: _muted,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF351F25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF8E3C4B),
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Color(0xFFFFB6C1),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
              SizedBox(
                width: double.infinity,
                height: 58,
                child: FilledButton(
                  onPressed: _isLoading ? null : _continueWithGoogle,
                  style: FilledButton.styleFrom(
                    backgroundColor: _mint,
                    foregroundColor: _background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: _background,
                    ),
                  )
                      : const Text('Continue with Google'),
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'Your Google account creates your SmartHealth account on first sign-in.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}