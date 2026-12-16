import 'package:equatable/equatable.dart';
import 'package:cashier/features/clients/domain/entities/client_entity.dart';

abstract class ClientsState extends Equatable {
  const ClientsState();

  @override
  List<Object?> get props => [];
}

class ClientsInitial extends ClientsState {}

class ClientsLoading extends ClientsState {}

class ClientsLoaded extends ClientsState {
  final List<ClientEntity> clients;

  const ClientsLoaded(this.clients);

  @override
  List<Object?> get props => [clients];
}

class ClientsError extends ClientsState {
  final String message;

  const ClientsError(this.message);

  @override
  List<Object?> get props => [message];
}

class ClientOperationSuccess extends ClientsState {
  final String message;

  const ClientOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
} 