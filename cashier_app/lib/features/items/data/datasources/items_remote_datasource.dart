import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cashier/features/items/data/models/item_model.dart';

abstract class ItemsRemoteDataSource {
  Stream<List<ItemModel>> getItems();
  Future<void> addItem(ItemModel item);
  Future<void> updateItem(ItemModel item);
  Future<void> deleteItem(String id);
}

class ItemsRemoteDataSourceImpl implements ItemsRemoteDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<ItemModel>> getItems() {
    return _firestore.collection('item').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id; // Add the document ID to the data
        return ItemModel.fromJson(data);
      }).toList();
    });
  }

  @override
  Future<void> addItem(ItemModel item) async {
    await _firestore.collection('item').add(item.toJson());
  }

  @override
  Future<void> updateItem(ItemModel item) async {
    await _firestore.collection('item').doc(item.id).update(item.toJson());
  }

  @override
  Future<void> deleteItem(String id) async {
    await _firestore.collection('item').doc(id).delete();
  }
} 