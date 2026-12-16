import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/domain/entities/item_entity.dart';

// Placeholder for stock remote data source
abstract class StockRemoteDataSource {}

class StockRemoteDataSourceImpl implements StockRemoteDataSource {
  final CollectionReference _itemsCollection = 
      FirebaseFirestore.instance.collection('item');

  @override
  Stream<List<ItemEntity>> getItems() {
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
  Future<void> updateItem(ItemEntity item) async {
    await _itemsCollection.doc(item.id).update({
      'Title': item.title,
      'BuyPrice': item.buyprice,
      'SellPrice': item.sellprice,
      'Quantity': item.quantity,
      'TotalSoldQuantity': item.totalSoldQuantity,
      'imageUrl': item.imageUrl,
      'typeIds': item.typeIds,
    });
  }

  @override
  Future<void> deleteItem(String itemId) async {
    await _itemsCollection.doc(itemId).delete();
  }

  @override
  Future<void> updateItemQuantity(String itemId, int newQuantity) async {
    await _itemsCollection.doc(itemId).update({
      'Quantity': newQuantity,
    });
  }
} 