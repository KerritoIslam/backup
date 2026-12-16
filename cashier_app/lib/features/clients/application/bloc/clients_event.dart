import 'package:equatable/equatable.dart';
import 'package:cashier/features/clients/domain/entities/client_entity.dart';

abstract class ClientsEvent extends Equatable {
  const ClientsEvent();

  @override
  List<Object?> get props => [];
}

class LoadClients extends ClientsEvent {}

class AddClient extends ClientsEvent {
  final ClientEntity client;

  const AddClient(this.client);

  @override
  List<Object?> get props => [client];
}

class UpdateClient extends ClientsEvent {
  final ClientEntity client;

  const UpdateClient(this.client);

  @override
  List<Object?> get props => [client];
}

class DeleteClient extends ClientsEvent {
  final String id;

  const DeleteClient(this.id);

  @override
  List<Object?> get props => [id];
}

class ClientsChanged extends ClientsEvent {
  final List<ClientEntity> clients;
  const ClientsChanged(this.clients);
  @override
  List<Object?> get props => [clients];
}

class ClientsErrorOccurred extends ClientsEvent {
  final String message;
  const ClientsErrorOccurred(this.message);
  @override
  List<Object?> get props => [message];
} 