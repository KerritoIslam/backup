abstract class AuthService {
  /// Sign in with provided credentials. Returns true on success.
  Future<bool> signIn({required String username, required String password});

  /// Sign in using OAuth provider. Returns true on success.
  /// [provider] - OAuth provider name (e.g., 'google', 'github', 'facebook')
  /// [backendUrl] - Your backend OAuth endpoint
  Future<bool> signInWithOAuth({
    required String provider,
    required String backendUrl,
  });

  /// Register a new user. Returns true on success.
  Future<bool> register({
    required String username,
    required String email,
    required String password,
  });

  /// Sign out the current user.
  Future<void> signOut();

  /// Whether a user is currently signed in.
  Future<bool> isSignedIn();

  /// Get a simple current user identifier (null if not signed in)
  Future<String?> currentUserId();
}
