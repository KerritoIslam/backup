import 'package:equatable/equatable.dart';

/// Registration states
abstract class RegistrationState extends Equatable {
  const RegistrationState();

  @override
  List<Object?> get props => [];
}

class RegistrationInitial extends RegistrationState {}

class RegistrationLoading extends RegistrationState {}

class RegistrationSuccess extends RegistrationState {
  final String message;

  const RegistrationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class RegistrationError extends RegistrationState {
  final String message;
  final Map<String, String>? fieldErrors;

  const RegistrationError(this.message, {this.fieldErrors});

  @override
  List<Object?> get props => [message, fieldErrors];
}
