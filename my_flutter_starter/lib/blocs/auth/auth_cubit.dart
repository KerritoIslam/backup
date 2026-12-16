import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../services/auth/auth_service.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService;

  AuthCubit(this._authService) : super(AuthInitial()) {
    _init();
  }

  Future<void> _init() async {
    final signedIn = await _authService.isSignedIn();
    if (signedIn) {
      final id = await _authService.currentUserId();
      emit(Authenticated(id));
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> signIn(String username, String password) async {
    emit(AuthLoading());
    final ok = await _authService.signIn(username: username, password: password);
    if (ok) {
      final id = await _authService.currentUserId();
      emit(Authenticated(id));
    } else {
      emit(AuthError('Invalid credentials'));
      emit(Unauthenticated());
    }
  }

  Future<void> signInWithOAuth({
    required String provider,
    required String backendUrl,
  }) async {
    emit(AuthLoading());
    try {
      final ok = await _authService.signInWithOAuth(
        provider: provider,
        backendUrl: backendUrl,
      );
      if (ok) {
        final id = await _authService.currentUserId();
        emit(Authenticated(id));
      } else {
        emit(AuthError('OAuth authentication failed'));
        emit(Unauthenticated());
      }
    } catch (e) {
      emit(AuthError('OAuth error: $e'));
      emit(Unauthenticated());
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    emit(Unauthenticated());
  }
}
