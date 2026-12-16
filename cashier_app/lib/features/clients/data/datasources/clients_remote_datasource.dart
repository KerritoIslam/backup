import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cashier/features/clients/data/models/client_model.dart';

abstract class ClientsRemoteDataSource {
  Stream<List<ClientModel>> getClients();
  Future<void> addClient(ClientModel client);
  Future<void> updateClient(ClientModel client);
  Future<void> deleteClient(String id);
}

class ClientsRemoteDataSourceImpl implements ClientsRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<ClientModel>> getClients() {
    print('ClientsRemoteDataSource: Getting clients from Firestore');
    return _firestore.collection('clients').snapshots().map((snapshot) {
      print('ClientsRemoteDataSource: Received ${snapshot.docs.length} clients from Firestore');
      final clients = <ClientModel>[];
      
      for (final doc in snapshot.docs) {
        try {
          print('ClientsRemoteDataSource: Processing client ${doc.id} with data: ${doc.data()}');
          final client = ClientModel.fromJson(doc.data(), doc.id);
          clients.add(client);
        } catch (e) {
          print('ClientsRemoteDataSource: Error processing client ${doc.id}: $e');
          // Skip this client and continue with others
        }
      }
      
      print('ClientsRemoteDataSource: Successfully converted ${clients.length} clients to models');
      return clients;
    }).handleError((error) {
      print('ClientsRemoteDataSource: Error in stream: $error');
      return <ClientModel>[];
    });
  }

  @override
  Future<void> addClient(ClientModel client) async {
    await _firestore.collection('clients').add(client.toJson());
  }

  @override
  Future<void> updateClient(ClientModel client) async {
    await _firestore.collection('clients').doc(client.id).update(client.toJson());
  }

  @override
  Future<void> deleteClient(String id) async {
    await _firestore.collection('clients').doc(id).delete();
  }
} 