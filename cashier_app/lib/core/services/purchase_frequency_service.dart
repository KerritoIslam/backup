import 'package:cloud_firestore/cloud_firestore.dart';

class PurchaseFrequencyService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference _getCollection(String clientId) {
    return _firestore
        .collection('clients')
        .doc(clientId)
        .collection('itemFrequency');
  }

  static Future<void> recordSale(String clientId, List<Map<String, dynamic>> items) async {
    if (clientId.isEmpty) return;
    final batch = _firestore.batch();
    final collectionRef = _getCollection(clientId);

    for (final item in items) {
      final itemId = item['id'] as String?;
      final title = item['title'] as String? ?? '';
      final quantity = item['quantity'] as int? ?? 0;
      if (itemId == null) continue;

      final docRef = collectionRef.doc(itemId);
      batch.set(docRef, {
        'itemId': itemId,
        'itemName': title,
        'count': FieldValue.increment(1),
        'totalQuantity': FieldValue.increment(quantity),
        'lastPurchased': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    await batch.commit();
  }

  static Future<Map<String, int>> getClientFrequencies(String clientId) async {
    if (clientId.isEmpty) return {};
    try {
      final snapshot = await _getCollection(clientId)
          .orderBy('count', descending: true)
          .get();

      return {
        for (final doc in snapshot.docs)
          (doc.data() as Map<String, dynamic>)['itemId'] as String:
              ((doc.data() as Map<String, dynamic>)['count'] as num).toInt(),
      };
    } catch (e) {
      print('Error fetching frequencies: $e');
      return {};
    }
  }

  static Future<Map<String, int>> getAllTimeFrequencies() async {
    try {
      final snapshot = await _firestore
          .collection('globalItemFrequency')
          .orderBy('count', descending: true)
          .get();

      return {
        for (final doc in snapshot.docs)
          doc.id:
              ((doc.data() as Map<String, dynamic>)['count'] as num).toInt(),
      };
    } catch (e) {
      print('Error fetching global frequencies: $e');
      return {};
    }
  }
}
