import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:cashier/features/auth/application/bloc/auth_event.dart';
import 'package:cashier/features/auth/application/bloc/auth_state.dart';
import 'package:cashier/features/auth/domain/entities/user_entity.dart';
import 'package:cashier/features/auth/domain/repositories/auth_repository.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;
  StreamSubscription<UserEntity?>? _authSubscription;

  AuthBloc(this._repository) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<SignInRequested>(_onSignInRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<SignOutRequested>(_onSignOutRequested);
    on<AuthUserChanged>((event, emit) {
      if (event.user != null) {
        emit(Authenticated(event.user!));
      } else {
        emit(Unauthenticated());
      }
    });
    on<AuthErrorOccurred>((event, emit) {
      emit(AuthError(event.message));
    });
  }

  Future<void> _onAuthCheckRequested(AuthCheckRequested event, Emitter<AuthState> emit) async {
    print('Auth check requested');
    emit(AuthLoading());
    try {
      final currentUser = await _repository.getCurrentUser();
      if (currentUser != null) {
        print('Current user found: ${currentUser.name}');
        if (!emit.isDone) {
          emit(Authenticated(currentUser));
        }
        return;
      }
      print('No current user found, emitting unauthenticated');
      if (!emit.isDone) {
        emit(Unauthenticated());
      }
      await _authSubscription?.cancel();
      _authSubscription = _repository.authStateChanges().listen(
        (user) {
          add(AuthUserChanged(user));
        },
        onError: (error) {
          add(AuthErrorOccurred(error.toString()));
        },
      );
    } catch (error) {
      print('Auth check error: $error');
      if (!emit.isDone) {
        emit(AuthError(error.toString()));
      }
    }
  }

  Future<void> _onSignInRequested(SignInRequested event, Emitter<AuthState> emit) async {
    print('Sign in requested for: ${event.email}');
    emit(AuthLoading());
    try {
      await _repository.signIn(event.email, event.password);
      print('Sign in completed successfully');
      // Don't emit any state here - let the auth state change listener handle it
      // The auth state change will be triggered by the Firebase Auth state change
    } catch (error) {
      print('Sign in error: $error');
      if (!emit.isDone) {
        emit(AuthError(error.toString()));
      }
    }
  }

  Future<void> _onSignUpRequested(SignUpRequested event, Emitter<AuthState> emit) async {
    print('Sign up requested for: ${event.email} with name: ${event.name}');
    emit(AuthLoading());
    try {
      await _repository.signUp(event.email, event.password, event.name);
      print('Sign up completed successfully');
      // Don't emit any state here - let the auth state change listener handle it
      // The auth state change will be triggered by the Firebase Auth state change
    } catch (error) {
      print('Sign up error: $error');
      if (!emit.isDone) {
        emit(AuthError(error.toString()));
      }
    }
  }

  Future<void> _onSignOutRequested(SignOutRequested event, Emitter<AuthState> emit) async {
    print('Sign out requested');
    emit(AuthLoading());
    try {
      await _repository.signOut();
      print('Sign out completed successfully');
      // The auth state change listener should handle the state change,
      // but we'll emit unauthenticated immediately to avoid getting stuck
      emit(Unauthenticated());
    } catch (error) {
      print('Sign out error: $error');
      emit(AuthError(error.toString()));
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
} 