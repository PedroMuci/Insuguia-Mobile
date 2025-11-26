import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginGuard extends StatefulWidget {
  final Widget child;

  const LoginGuard({super.key, required this.child});

  @override
  State<LoginGuard> createState() => _LoginGuardState();
}

class _LoginGuardState extends State<LoginGuard> {
  bool _checking = true;
  bool _allowed = false;

  @override
  void initState() {
    super.initState();
    _validate();
  }

  Future<void> _validate() async {
    final ok = await AuthService.instance.requireLogin(context);

    if (!mounted) return;

    setState(() {
      _allowed = ok;
      _checking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
        ),
      );
    }

    if (!_allowed) {
      return const SizedBox.shrink();
    }

    return widget.child;
  }
}
