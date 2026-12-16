import 'package:flutter_bloc/flutter_bloc.dart';
import 'registration_state.dart';
import '../../services/auth/auth_service.dart';
import '../../utils/logger.dart';
import '../../utils/validators.dart';
import '../../core/exceptions/app_exceptions.dart';

/// Registration cubit for user signup
class RegistrationCubit extends Cubit<RegistrationState> {
  final AuthService _authService;

  RegistrationCubit(this._authService) : super(RegistrationInitial());

  Future<void> register({
    required String username,
    required String email,
    required String password,
    String? confirmPassword,
  }) async {
    // Validate inputs
    final Map<String, String> fieldErrors = {};

    final usernameError = Validators.username(username);
    if (usernameError != null) {
      fieldErrors['username'] = usernameError;
    }

    final emailError = Validators.email(email);
    if (emailError != null) {
      fieldErrors['email'] = emailError;
    }

    final passwordError = Validators.password(password);
    if (passwordError != null) {
      fieldErrors['password'] = passwordError;
    }

    if (fieldErrors.isNotEmpty) {
      emit(RegistrationError('Please fix the errors', fieldErrors: fieldErrors));
      return;
    }

    emit(RegistrationLoading());
    AppLogger.info('Attempting registration for: $username');

    try {
      final success = await _authService.register(
        username: username,
        email: email,
        password: password,
      );

      if (success) {
        AppLogger.info('Registration successful for: $username');
        emit(const RegistrationSuccess('Account created successfully!'));
      } else {
        AppLogger.warning('Registration failed for: $username');
        emit(const RegistrationError('Registration failed. Please try again.'));
      }
    } on ValidationException catch (e) {
      AppLogger.error('Registration validation error', e);
      emit(RegistrationError(e.message, fieldErrors: e.fieldErrors));
    } on AuthenticationException catch (e) {
      AppLogger.error('Registration auth error', e);
      emit(RegistrationError(e.message));
    } on NetworkException catch (e) {
      AppLogger.error('Registration network error', e);
      emit(RegistrationError(e.message));
    } catch (e) {
      AppLogger.error('Registration unexpected error', e);
      emit(const RegistrationError('An unexpected error occurred'));
    }
  }

  void reset() {
    emit(RegistrationInitial());
  }
}
