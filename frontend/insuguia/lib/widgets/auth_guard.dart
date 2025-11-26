import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../screens/login_required_screen.dart';

class AuthGuard extends StatelessWidget {
  final Widget child;

  const AuthGuard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;

    if (!auth.isLoggedIn) {
      return const LoginRequiredScreen();
    }

    return child;
  }
}
