import 'package:cashier/features/clients/data/datasources/clients_remote_datasource.dart';
import 'package:cashier/features/clients/data/models/client_model.dart';
import 'package:cashier/features/clients/domain/entities/client_entity.dart';
import 'package:cashier/features/clients/domain/repositories/clients_repository.dart';

class ClientsRepositoryImpl implements ClientsRepository {
  final ClientsRemoteDataSource _remoteDataSource;

  ClientsRepositoryImpl(this._remoteDataSource);

  @override
  Stream<List<ClientEntity>> getClients() {
    print('ClientsRepository: Getting clients from data source');
    return _remoteDataSource.getClients().map((clientModels) {
      print('ClientsRepository: Converting ${clientModels.length} client models to entities');
      final entities = clientModels.map((model) => model.toEntity()).toList();
      print('ClientsRepository: Converted to ${entities.length} client entities');
      return entities;
    });
  }

  @override
  Future<void> addClient(ClientEntity client) async {
    final clientModel = ClientModel(
      id: client.id,
      title: client.title,
      phone: client.phone,
      dept: client.dept,
      editedItems: client.editedItems,
    );
    await _remoteDataSource.addClient(clientModel);
  }

  @override
  Future<void> updateClient(ClientEntity client) async {
    final clientModel = ClientModel(
      id: client.id,
      title: client.title,
      phone: client.phone,
      dept: client.dept,
      editedItems: client.editedItems,
    );
    await _remoteDataSource.updateClient(clientModel);
  }

  @override
  Future<void> deleteClient(String id) async {
    await _remoteDataSource.deleteClient(id);
  }
} 