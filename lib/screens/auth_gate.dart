import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';

import '../services/admin_auth_service.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AdminAuthService _authService = AdminAuthService();
  bool _checking = true;
  bool _isAdmin = false;
  String? _error;
  StreamSubscription<AuthState>? _subscription;

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _subscription = Supabase.instance.client.auth.onAuthStateChange.listen((_) {
      _bootstrap();
    });
  }

  Future<void> _bootstrap() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _isAdmin = false;
        _error = null;
      });
      return;
    }

    final admin = await _authService.verifyCurrentSession();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _isAdmin = admin;
      _error = admin ? null : 'This account is not registered as an administrator.';
    });

    if (!admin) {
      await _authService.signOut();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_isAdmin) {
      final email = Supabase.instance.client.auth.currentUser?.email ?? '';
      return DashboardScreen(userEmail: email);
    }

    return LoginScreen(initialMessage: _error);
  }
}
