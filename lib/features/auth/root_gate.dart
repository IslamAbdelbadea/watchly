import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../data/auth_service.dart';
import '../../data/local/app_prefs.dart';
import '../onboarding/onboarding_screen.dart';
import '../shell/app_shell.dart';
import 'login_screen.dart';

/// Decides what the app shows first: onboarding, sign-in, or the main shell.
/// Auth changes flow through here, so signing out returns to the sign-in
/// screen without any manual navigation.
class RootGate extends StatefulWidget {
  const RootGate({super.key});

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  late bool _onboardingDone =
      AppPrefs.instance.getBool(AppPrefs.onboardingKey) ?? false;

  @override
  Widget build(BuildContext context) {
    if (!_onboardingDone) {
      return OnboardingScreen(
        onDone: () => setState(() => _onboardingDone = true),
      );
    }
    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges,
      initialData: AuthService.instance.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          child: user == null
              ? const LoginScreen(key: ValueKey('login'))
              : const AppShell(key: ValueKey('shell')),
        );
      },
    );
  }
}
