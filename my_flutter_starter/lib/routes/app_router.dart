import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/login_screen.dart';
import '../screens/registration_screen.dart';
import '../screens/home_screen.dart';
import '../screens/example_api_screen.dart';
import '../screens/nfc_scanner_screen.dart';
import '../blocs/auth/auth_cubit.dart';

class AppRouter {
  final AuthCubit authCubit;

  AppRouter(this.authCubit);

  late final GoRouter router = GoRouter(
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: _guard,
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => HomeScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => RegistrationScreen(),
      ),
      GoRoute(
        path: '/example',
        name: 'example',
        builder: (context, state) => const ExampleApiScreen(),
      ),
      GoRoute(
        path: '/nfc',
        name: 'nfc',
        builder: (context, state) => const NfcScannerScreen(),
      ),
      // Add more routes here as needed
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.error?.toString() ?? 'Unknown error',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );

  // Auth guard - redirect logic
  String? _guard(BuildContext context, GoRouterState state) {
    final isAuthenticated = authCubit.state.isAuthenticated;
    final isGoingToAuth = state.matchedLocation == '/login' ||
        state.matchedLocation == '/register';

    // If not authenticated and not going to auth pages, redirect to login
    if (!isAuthenticated && !isGoingToAuth) {
      return '/login';
    }

    // If authenticated and trying to access auth pages, redirect to home
    if (isAuthenticated && isGoingToAuth) {
      return '/';
    }

    // No redirect needed
    return null;
  }
}

/// Helper class to refresh GoRouter when auth state changes
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
