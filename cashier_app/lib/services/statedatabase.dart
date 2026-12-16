import 'package:cashier/core/models/item.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StatsDatabase {
  final statsCollection = FirebaseFirestore.instance.collection('stats');

  Future<void> addStats({
    required String title,
    dynamic content,
  }) async {
    try {
      await statsCollection.add({
        'Title': title,
        'Content': content,
      });
    } catch (e) {
      // Handle the error here
      print('Error adding stats: $e');
    }
  }

  Future<void> updateStats({
    required String title,
    dynamic content,
  }) async {
    await statsCollection.doc(title).set({
      'Title': title,
      'Content': content,
    });
  }

  Future<void> addtohistory(
    String sellername,
    String clientname,
    List<Item> solditems,
    double total,
    double got,
    DateTime date,
    {bool isSell = true, double oldDebt = 0.0, double newDebt = 0.0}
  ) async {
    try {
      final operation = {
        'operationType': isSell ? 'sell' : 'purchase',
        'user': sellername,
        'client': isSell ? clientname : null,
        'items': solditems
            .where((e) => (e.soldQuantity ?? 0) > 0)
            .map((e) => {
                  'id': e.id,
                  'title': e.title,
                  'quantity': e.soldQuantity ?? 0,
                })
            .toList(),
        'total': total,
        'paid': got,
        'timestamp': Timestamp.fromDate(date),
        'oldDebt': oldDebt,
        'newDebt': newDebt,
      };
      print('Adding operation to history:');
      print(operation);
      final docRef = statsCollection.doc('History');
      await docRef.set({
        'Content': FieldValue.arrayUnion([operation])
      }, SetOptions(merge: true));
      print('Operation added successfully.');
    } catch (e) {
      print('Error adding operation to history: $e');
    }
  }

  Future<void> clearHistory() async {
    await updateStats(title: 'History', content: []);
  }
}
