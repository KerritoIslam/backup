import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  String? id;
  DatabaseService({this.id});

  final CollectionReference itemCollection =
      FirebaseFirestore.instance.collection('item');
  Future<String> addItem({
    required String title,
    double? buyprice,
    double? sellprice,
    String? lable,
    int? quantity,
    int? totalSoldQuantity,
  }) async {
    try {
      final docRef = await itemCollection.add({
        'Title': title,
        'BuyPrice': buyprice,
        'SellPrice': sellprice,
        'lable': lable,
        'Quantity': quantity,
        'TotalSoldQuantity': totalSoldQuantity,
      });
      return docRef.id;
    } catch (e) {
      // Handle the error here
      print('Error adding item: $e');
      return '';
    }
  }

  Stream<QuerySnapshot> get items {
    try {
      return itemCollection.snapshots();
    } catch (e) {
      // Handle the error here
      print('Error getting items: $e');
      return Stream.empty();
    }
  }

  Future<void> updateItem({
    required String id,
    required String title,
    double? buyprice,
    double? sellprice,
    String? lable,
    int? quantity,
    int? totalSoldQuantity,
  }) async {
    await itemCollection.doc(id).set({
      'Title': title,
      'BuyPrice': buyprice,
      'SellPrice': sellprice,
      'Quantity': quantity,
      'lable': lable,
      'TotalSoldQuantity': totalSoldQuantity,
    });
  }

  Future<void> deleteItem(String id) async {
    await itemCollection.doc(id).delete();
  }

  dynamic getDataFromId(String id, String field) async {
    final doc = await itemCollection.doc(id).get();
    return doc[field];
  }
}
