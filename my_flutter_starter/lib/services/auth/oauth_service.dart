import 'dart:async';
import 'package:url_launcher/url_launcher.dart';
import 'package:uni_links/uni_links.dart';
import '../../utils/logger.dart';

/// Service to handle OAuth flow with external browser and deep linking
class OAuthService {
  StreamSubscription? _sub;
  
  /// The deep link scheme used for OAuth callback
  /// Format: myflutterstarter://oauth-callback?token=xxx&refresh_token=yyy
  static const String callbackScheme = 'myflutterstarter';
  static const String callbackHost = 'oauth-callback';
  static const String callbackUrl = '$callbackScheme://$callbackHost';

  /// Initiates OAuth flow by requesting auth URL from backend
  /// and opening it in external browser
  /// 
  /// [backendUrl] - Your backend endpoint that returns the OAuth URL
  /// [provider] - OAuth provider name (e.g., 'google', 'github', 'facebook')
  /// 
  /// Returns a [Future] that completes with the OAuth tokens when
  /// the user is redirected back to the app
  Future<OAuthResult> initiateOAuthFlow({
    required String backendUrl,
    required String provider,
  }) async {
    try {
      AppLogger.info('Initiating OAuth flow with provider: $provider');
      
      // 1. Request OAuth URL from your backend
      final authUrl = await _getAuthUrlFromBackend(backendUrl, provider);
      AppLogger.info('Received auth URL from backend');
      
      // 2. Set up deep link listener BEFORE opening browser
      final completer = Completer<OAuthResult>();
      _setupDeepLinkListener(completer);
      
      // 3. Open OAuth URL in external browser
      final launched = await _launchAuthUrl(authUrl);
      if (!launched) {
        completer.completeError(
          OAuthException('Failed to launch OAuth URL in browser'),
        );
      }
      
      // 4. Wait for deep link callback with timeout
      return await completer.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () {
          _cancelDeepLinkListener();
          throw OAuthException('OAuth flow timed out');
        },
      );
    } catch (e) {
      AppLogger.error('OAuth flow failed', e);
      _cancelDeepLinkListener();
      rethrow;
    }
  }

  /// Requests the OAuth authorization URL from your backend
  Future<String> _getAuthUrlFromBackend(String backendUrl, String provider) async {
    try {
      // TODO: Replace with actual HTTP call to your backend
      // Example using http package:
      // final response = await http.post(
      //   Uri.parse('$backendUrl/auth/oauth/initiate'),
      //   headers: {'Content-Type': 'application/json'},
      //   body: json.encode({
      //     'provider': provider,
      //     'redirect_uri': callbackUrl,
      //   }),
      // );
      // 
      // if (response.statusCode == 200) {
      //   final data = json.decode(response.body);
      //   return data['auth_url'];
      // } else {
      //   throw OAuthException('Backend returned ${response.statusCode}');
      // }
      
      // For now, returning placeholder URL
      // Replace this with your actual backend call
      AppLogger.warning('Using placeholder OAuth URL - implement backend call');
      return 'https://your-oauth-provider.com/authorize?redirect_uri=$callbackUrl';
    } catch (e) {
      throw OAuthException('Failed to get auth URL from backend: $e');
    }
  }

  /// Launches the OAuth URL in external browser
  Future<bool> _launchAuthUrl(String authUrl) async {
    try {
      final uri = Uri.parse(authUrl);
      AppLogger.info('Launching OAuth URL in external browser');
      
      return await launchUrl(
        uri,
        mode: LaunchMode.externalApplication, // Force external browser
      );
    } catch (e) {
      AppLogger.error('Failed to launch OAuth URL', e);
      return false;
    }
  }

  /// Sets up listener for deep link callbacks
  void _setupDeepLinkListener(Completer<OAuthResult> completer) {
    AppLogger.info('Setting up deep link listener');
    
    _sub = uriLinkStream.listen(
      (Uri? uri) {
        if (uri != null) {
          AppLogger.info('Received deep link: $uri');
          _handleDeepLink(uri, completer);
        }
      },
      onError: (err) {
        AppLogger.error('Deep link error', err);
        if (!completer.isCompleted) {
          completer.completeError(
            OAuthException('Deep link error: $err'),
          );
        }
        _cancelDeepLinkListener();
      },
    );
    
    // Also check for initial link (if app was closed)
    _checkInitialLink(completer);
  }

  /// Checks if app was opened via deep link
  Future<void> _checkInitialLink(Completer<OAuthResult> completer) async {
    try {
      final initialUri = await getInitialUri();
      if (initialUri != null && !completer.isCompleted) {
        AppLogger.info('App opened with deep link: $initialUri');
        _handleDeepLink(initialUri, completer);
      }
    } catch (e) {
      AppLogger.error('Error checking initial link', e);
    }
  }

  /// Handles incoming deep link and extracts OAuth tokens
  void _handleDeepLink(Uri uri, Completer<OAuthResult> completer) {
    try {
      // Check if this is our OAuth callback
      if (uri.scheme == callbackScheme && uri.host == callbackHost) {
        AppLogger.info('Processing OAuth callback');
        
        // Extract tokens from query parameters
        final token = uri.queryParameters['token'];
        final refreshToken = uri.queryParameters['refresh_token'];
        final error = uri.queryParameters['error'];
        final errorDescription = uri.queryParameters['error_description'];
        
        if (error != null) {
          AppLogger.error('OAuth error: $error - $errorDescription');
          if (!completer.isCompleted) {
            completer.completeError(
              OAuthException('OAuth failed: $error - $errorDescription'),
            );
          }
        } else if (token != null) {
          AppLogger.info('OAuth tokens received successfully');
          if (!completer.isCompleted) {
            completer.complete(OAuthResult(
              accessToken: token,
              refreshToken: refreshToken,
            ));
          }
        } else {
          AppLogger.error('No token in OAuth callback');
          if (!completer.isCompleted) {
            completer.completeError(
              OAuthException('No token received in OAuth callback'),
            );
          }
        }
        
        _cancelDeepLinkListener();
      }
    } catch (e) {
      AppLogger.error('Error handling deep link', e);
      if (!completer.isCompleted) {
        completer.completeError(OAuthException('Failed to process OAuth callback: $e'));
      }
      _cancelDeepLinkListener();
    }
  }

  /// Cancels deep link listener
  void _cancelDeepLinkListener() {
    _sub?.cancel();
    _sub = null;
  }

  /// Cleanup resources
  void dispose() {
    _cancelDeepLinkListener();
  }
}

/// Result of OAuth flow containing tokens
class OAuthResult {
  final String accessToken;
  final String? refreshToken;

  OAuthResult({
    required this.accessToken,
    this.refreshToken,
  });

  @override
  String toString() => 'OAuthResult(accessToken: ${accessToken.substring(0, 10)}..., refreshToken: ${refreshToken?.substring(0, 10)}...)';
}

/// Exception thrown during OAuth flow
class OAuthException implements Exception {
  final String message;

  OAuthException(this.message);

  @override
  String toString() => 'OAuthException: $message';
}
