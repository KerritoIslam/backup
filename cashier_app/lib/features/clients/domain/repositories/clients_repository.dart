import 'package:cashier/features/clients/domain/entities/client_entity.dart';

abstract class ClientsRepository {
  Stream<List<ClientEntity>> getClients();
  Future<void> addClient(ClientEntity client);
  Future<void> updateClient(ClientEntity client);
  Future<void> deleteClient(String id);
} 