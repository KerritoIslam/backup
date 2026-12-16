import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/domain/entities/item_entity.dart';
import '../models/purchase_model.dart';

// Placeholder for income remote data source
abstract class IncomeRemoteDataSource {}

class IncomeRemoteDataSourceImpl implements IncomeRemoteDataSource {
  final CollectionReference _itemsCollection = 
      FirebaseFirestore.instance.collection('item');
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
  Future<void> updateItemStock(String itemId, int newQuantity) async {
    await _itemsCollection.doc(itemId).update({
      'Quantity': newQuantity,
    });
  }

  @override
  Future<void> savePurchaseHistory(PurchaseModel purchase) async {
    await _statsCollection.doc('History').set({
      'Content': FieldValue.arrayUnion([purchase.toFirestore()]),
    }, SetOptions(merge: true));
  }
} 