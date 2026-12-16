import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/domain/entities/item_entity.dart';
import '../../../core/domain/entities/client_entity.dart';
import '../models/sale_model.dart';

// Placeholder for outcome remote data source
abstract class OutcomeRemoteDataSource {}

class OutcomeRemoteDataSourceImpl implements OutcomeRemoteDataSource {
  final CollectionReference _itemsCollection = 
      FirebaseFirestore.instance.collection('item');
  final CollectionReference _clientsCollection = 
      FirebaseFirestore.instance.collection('clients');
  final CollectionReference _statsCollection = 
      FirebaseFirestore.instance.collection('stats');

  @override
  Stream<List<ItemEntity>> getAvailableItems() {
    return _itemsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return ItemEntity(
          id: doc.id,
          title: data['Title'] as String? ?? '',
          buyprice: (data['BuyPrice'] as num?)?.toDouble(),
          sellprice: (data['SellPrice'] as num?)?.toDouble(),
          quantity: data['Quantity'] as int?,
          totalSoldQuantity: data['TotalSoldQuantity'] as int?,
          imageUrl: data['imageUrl'] as String?,
          typeIds: (data['typeIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        );
      }).toList();
    });
  }

  @override
  Stream<List<ClientEntity>> getClients() {
    return _clientsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return ClientEntity(
          id: doc.id,
          title: data['Title'] as String? ?? '',
          phone: data['Phone'] as String?,
          dept: (data['Dept'] as num?)?.toDouble() ?? 0.0,
          editedItems: data['EditedItems'] as List<Map<String, dynamic>>?,
        );
      }).toList();
    });
  }

  @override
  Future<void> updateItemStock(String itemId, int newQuantity, int newTotalSold) async {
    await _itemsCollection.doc(itemId).update({
      'Quantity': newQuantity,
      'TotalSoldQuantity': newTotalSold,
    });
  }

  @override
  Future<void> saveSaleHistory(SaleModel sale) async {
    await _statsCollection.doc('History').set({
      'Content': FieldValue.arrayUnion([sale.toFirestore()]),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> updateClientDebt(String clientId, double newDebt) async {
    await _clientsCollection.doc(clientId).update({
      'Dept': newDebt,
    });
  }
} 