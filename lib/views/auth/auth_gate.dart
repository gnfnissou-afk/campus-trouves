import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../home/home_screen.dart';
import 'login_screen.dart';
import 'verify_email_screen.dart';

/// Choisit l'écran selon la session Firebase, conservée au redémarrage.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    if (!auth.ready) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (!auth.isSignedIn) {
      return const LoginScreen();
    }
    if (auth.needsEmailVerification) {
      return const VerifyEmailScreen();
    }
    return const HomeScreen();
  }
}
