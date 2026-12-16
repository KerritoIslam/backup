import 'dart:async';
import 'auth_service.dart';

/// A simple in-memory mock auth service. Replace with FirebaseAuth or other provider.
class MockAuthService implements AuthService {
  String? _userId;

  @override
  Future<bool> signIn({required String username, required String password}) async {
    // Very simple mock: accept any non-empty credentials
    await Future.delayed(Duration(milliseconds: 400));
    if (username.isNotEmpty && password.isNotEmpty) {
      _userId = username;
      return true;
    }
    return false;
  }

  @override
  Future<bool> signInWithOAuth({
    required String provider,
    required String backendUrl,
  }) async {
    // Simple mock: simulate OAuth success
    await Future.delayed(Duration(milliseconds: 1000));
    _userId = 'oauth_user_${provider}_${DateTime.now().millisecondsSinceEpoch}';
    return true;
  }

  @override
  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    // Simple mock: accept any non-empty credentials
    await Future.delayed(Duration(milliseconds: 500));
    if (username.isNotEmpty && email.isNotEmpty && password.isNotEmpty) {
      // Don't auto-login on registration in mock
      return true;
    }
    return false;
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(Duration(milliseconds: 200));
    _userId = null;
  }

  @override
  Future<bool> isSignedIn() async {
    return _userId != null;
  }

  @override
  Future<String?> currentUserId() async => _userId;
}
