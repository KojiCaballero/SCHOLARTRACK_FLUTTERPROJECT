import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_service.dart';

class AdminAuthResult {
  final bool success;
  final String message;

  const AdminAuthResult({required this.success, required this.message});
}

class AdminAuthService {
  final SupabaseClient _client = SupabaseService.client;

  Future<bool> isAdminEmail(String email) async {
    final response = await _client.rpc('is_admin_email', params: {'p_email': email});
    return response == true;
  }

  Future<AdminAuthResult> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final adminAllowed = await isAdminEmail(email);
    if (!adminAllowed) {
      return const AdminAuthResult(
        success: false,
        message: 'This account is not registered as an administrator.',
      );
    }

    final authResponse = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = authResponse.user;
    if (user == null) {
      return const AdminAuthResult(success: false, message: 'Unable to sign in.');
    }

    final sessionAllowed = await _verifySignedInUserIsAdmin(user.email ?? email);
    if (!sessionAllowed) {
      await _client.auth.signOut();
      return const AdminAuthResult(
        success: false,
        message: 'This account is not an administrator.',
      );
    }

    return const AdminAuthResult(success: true, message: 'Login successful.');
  }

  Future<AdminAuthResult> signInWithGoogle({required String redirectTo}) async {
    await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectTo,
    );
    return const AdminAuthResult(
      success: true,
      message: 'Continue the Google sign-in in the browser.',
    );
  }

  Future<bool> verifyCurrentSession() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return false;
    }

    final email = user.email;
    if (email == null || email.isEmpty) {
      return false;
    }

    return _verifySignedInUserIsAdmin(email);
  }

  Future<bool> _verifySignedInUserIsAdmin(String email) async {
    final response = await _client.rpc('is_admin_email', params: {'p_email': email});
    return response == true;
  }

  Future<void> signOut() => _client.auth.signOut();
}
