import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../constants/colors.dart';
import '../screens/dashboard_screen.dart';
import '../services/admin_auth_service.dart';
import 'alert_banner.dart';
import 'google_button.dart';
import 'input_field.dart';
import 'submit_button.dart';
import 'role_badge.dart';

class LoginCard extends StatefulWidget {
  final String? initialMessage;
  const LoginCard({super.key, this.initialMessage});

  @override
  State<LoginCard> createState() => _LoginCardState();
}

class _LoginCardState extends State<LoginCard> {
  final AdminAuthService _authService = AdminAuthService();
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure   = true;
  bool _loading   = false;
  String? _alertMsg;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialMessage != null) {
      _alertMsg = widget.initialMessage;
      _isSuccess = false;
    }
  }

  void _showAlert(String msg, {bool success = false}) =>
      setState(() { _alertMsg = msg; _isSuccess = success; });
  void _hideAlert() => setState(() => _alertMsg = null);
  void _togglePassword() => setState(() => _obscure = !_obscure);

  Future<void> _goToDashboard(String email) async {
    _showAlert('Login successful! Redirecting…', success: true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => DashboardScreen(userEmail: email)),
    );
  }

  Future<void> _handleLogin() async {
    _hideAlert();
    final email = _emailCtrl.text.trim();
    final pass  = _passwordCtrl.text;
    if (email.isEmpty) { _showAlert('Please enter your email address.'); return; }
    if (!email.contains('@')) { _showAlert('Please enter a valid email address.'); return; }
    if (pass.isEmpty)  { _showAlert('Please enter your password.'); return; }
    setState(() => _loading = true);
    final result = await _authService.signInWithPassword(email: email, password: pass);
    setState(() => _loading = false);
    if (!mounted) return;
    if (!result.success) {
      _showAlert(result.message);
      return;
    }
    await _goToDashboard(email);
  }

  Future<void> _handleGuest() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() => _loading = false);
    await _goToDashboard('guest@scholartrack.com');
  }

  Future<void> _handleGoogle() async {
    _hideAlert();
    setState(() => _loading = true);
    final result = await _authService.signInWithGoogle(
      redirectTo: kIsWeb ? Uri.base.origin : 'https://awcjmqsnajfqraeerxvi.supabase.co/auth/v1/callback',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!result.success) {
      _showAlert(result.message);
    }
  }

  @override
  void dispose() { _emailCtrl.dispose(); _passwordCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 420,
      padding: const EdgeInsets.fromLTRB(40, 44, 40, 40),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: kNavy.withOpacity(0.18), blurRadius: 64, offset: const Offset(0, 24))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const RoleBadge(),
          const SizedBox(height: 12),
          const Text('Welcome back', style: TextStyle(fontSize: 28, color: kNavy, fontWeight: FontWeight.w400)),
          const SizedBox(height: 6),
          const Text('Sign in to the Scholarship Office dashboard', style: TextStyle(fontSize: 14, color: kMuted)),
          const SizedBox(height: 24),
          if (_alertMsg != null) ...[
            AlertBanner(message: _alertMsg!, isSuccess: _isSuccess),
            const SizedBox(height: 14),
          ],
          GoogleButton(onPressed: _handleGoogle),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _loading ? null : _handleGuest,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                side: const BorderSide(color: kBorder, width: 1.5),
                foregroundColor: kText,
                backgroundColor: kCream,
              ),
              icon: const Icon(Icons.person_outline, size: 20, color: kMuted),
              label: const Text('Continue as Guest', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: kText)),
            ),
          ),
          const SizedBox(height: 22),
          const Row(
            children: [
              Expanded(child: Divider(color: kBorder, thickness: 1)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('or sign in with email', style: TextStyle(fontSize: 12, color: kMuted)),
              ),
              Expanded(child: Divider(color: kBorder, thickness: 1)),
            ],
          ),
          const SizedBox(height: 22),
          InputField(label: 'Email Address', controller: _emailCtrl, placeholder: 'admin@addu.edu.ph', prefixIcon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),
          InputField(label: 'Password', controller: _passwordCtrl, placeholder: '••••••••', prefixIcon: Icons.lock_outline_rounded, obscure: _obscure, suffixIcon: _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, onSuffixTap: _togglePassword),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () {},
              child: const Text('Forgot password?', style: TextStyle(fontSize: 12, color: kNavy, fontWeight: FontWeight.w500)),
            ),
          ),
          const SizedBox(height: 10),
          SubmitButton(loading: _loading, onPressed: _handleLogin),
          const SizedBox(height: 22),
          Center(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 12, color: kMuted),
                children: [
                  const TextSpan(text: 'Need access? '),
                  WidgetSpan(
                    child: GestureDetector(
                      onTap: () {},
                      child: const Text('Contact the IT Office', style: TextStyle(fontSize: 12, color: kNavy, fontWeight: FontWeight.w500)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}