import 'auth_service.dart';
import 'oauth_service.dart';
import '../api/api_service.dart';
import '../../utils/logger.dart';

/// REST API-based authentication service
/// 
/// This implementation handles auth via REST API endpoints.
/// It manages token storage and API client configuration automatically.
/// 
/// Expected REST endpoints:
/// - POST /auth/login - Login with username/password
/// - POST /auth/register - Register new user
/// - POST /auth/logout - Logout current user
/// - GET /auth/me - Get current authenticated user
class RestAuthService implements AuthService {
  final ApiService _apiService = ApiService.instance;
  final OAuthService _oauthService = OAuthService();

  @override
  Future<bool> signIn({required String username, required String password}) async {
    try {
      AppLogger.info('Attempting REST login for user: $username');
      
      final response = await _apiService.post(
        '/auth/login',
        data: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        
        // Expected response format:
        // {
        //   "token": "...",
        //   "refreshToken": "...",
        //   "user": { "id": "...", "username": "...", "email": "..." }
        // }
        
        final token = data['token'] as String?;
        final refreshToken = data['refreshToken'] as String?;
        
        if (token != null) {
          await ApiService.setToken(token);
          AppLogger.info('Token stored successfully');
        }
        
        if (refreshToken != null) {
          await ApiService.setRefreshToken(refreshToken);
          AppLogger.info('Refresh token stored successfully');
        }
        
        return token != null;
      }

      AppLogger.warning('Login failed with status code: ${response.statusCode}');
      return false;
    } catch (e) {
      AppLogger.error('Login exception', e);
      return false;
    }
  }

  @override
  Future<bool> signInWithOAuth({
    required String provider,
    required String backendUrl,
  }) async {
    try {
      AppLogger.info('Starting OAuth sign in with provider: $provider');
      
      // 1. Initiate OAuth flow - this will open browser and wait for callback
      final oauthResult = await _oauthService.initiateOAuthFlow(
        backendUrl: backendUrl,
        provider: provider,
      );
      
      AppLogger.info('OAuth flow completed, received tokens');
      
      // 2. Store tokens received from OAuth callback
      await ApiService.setToken(oauthResult.accessToken);
      if (oauthResult.refreshToken != null) {
        await ApiService.setRefreshToken(oauthResult.refreshToken!);
      }
      
      // 3. Verify token by fetching current user
      final response = await _apiService.get('/auth/me');
      
      if (response.statusCode == 200) {
        AppLogger.info('OAuth sign in successful');
        return true;
      } else {
        AppLogger.error('Failed to verify OAuth token with status: ${response.statusCode}');
        await ApiService.clearTokens();
        return false;
      }
    } catch (e) {
      AppLogger.error('OAuth sign in failed', e);
      await ApiService.clearTokens();
      return false;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      AppLogger.info('Attempting logout');
      
      // Call logout endpoint (optional - clears server-side session/token)
      await _apiService.post('/auth/logout');
    } catch (e) {
      AppLogger.error('Logout error', e);
      // Continue with local logout even if backend fails
    }

    // Clear tokens locally
    await ApiService.clearTokens();
    AppLogger.info('Tokens cleared, user logged out');
  }

  @override
  Future<bool> isSignedIn() async {
    final token = await ApiService.getToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<String?> currentUserId() async {
    try {
      // GET /auth/me returns current authenticated user
      // Expected response:
      // {
      //   "id": "...",
      //   "username": "...",
      //   "email": "..."
      // }
      
      final response = await _apiService.get('/auth/me');

      if (response.statusCode == 200) {
        final data = response.data;
        return data['id'] as String?;
      }

      return null;
    } catch (e) {
      AppLogger.error('Get current user error', e);
      return null;
    }
  }

  @override
  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      AppLogger.info('Attempting registration for user: $username');
      
      final response = await _apiService.post(
        '/auth/register',
        data: {
          'username': username,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        
        // Store tokens (some APIs automatically log in after registration)
        final token = data['token'] as String?;
        final refreshToken = data['refreshToken'] as String?;
        
        if (token != null) {
          await ApiService.setToken(token);
          AppLogger.info('Token stored after registration');
        }
        
        if (refreshToken != null) {
          await ApiService.setRefreshToken(refreshToken);
          AppLogger.info('Refresh token stored after registration');
        }
        
        return true;
      }

      AppLogger.warning('Registration failed with status code: ${response.statusCode}');
      return false;
    } catch (e) {
      AppLogger.error('Registration exception', e);
      return false;
    }
  }
  
  /// Cleanup resources
  void dispose() {
    _oauthService.dispose();
  }
}
