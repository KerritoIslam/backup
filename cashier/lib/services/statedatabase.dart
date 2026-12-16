import 'package:cashier/base/pages/models.dart';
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
  ) async {
    Future<bool> isDocumentEmpty(
        String collectionPath, String documentId) async {
      try {
        DocumentSnapshot documentSnapshot = await FirebaseFirestore.instance
            .collection(collectionPath)
            .doc(documentId)
            .get();

        // Check if the document exists and contains data
        if (documentSnapshot.exists && documentSnapshot.data() != null) {
          Map<String, dynamic>? data =
              documentSnapshot.data() as Map<String, dynamic>?;
          return data == null || data.isEmpty;
        } else {
          // Document does not exist or is empty
          return true;
        }
      } catch (e) {
        print('Error checking document: $e');
        return true; // Assuming document is empty in case of error
      }
    }

    bool isEmpty = await isDocumentEmpty('stats', 'History');
    if (isEmpty) {
      await updateStats(title: 'History', content: [
        {
          'Sellername': sellername,
          'Clientname': clientname,
          'Solditems': solditems.map((e) {
            num Total = ((e.soldQuantity) ?? 0) * e.sellprice!;
            return e.soldQuantity == 0
                ? null
                : '${e.title} x${e.soldQuantity} /USP:${e.sellprice} /TSP:$Total ';
          }).toList(),
          'Date': date,
          'Total': total,
          'got': got,
        }
      ]);
    } else {
      List<dynamic> content2 = await statsCollection
          .doc('History')
          .get()
          .then((value) => value['Content']);

      await updateStats(
          title: 'History',
          content: content2 +
              [
                {
                  'Sellername': sellername,
                  'Clientname': clientname,
                  'Solditems': solditems.map((e) {
                    num Total = ((e.soldQuantity) ?? 0) * (e.sellprice ??0 );
                    return e.soldQuantity == 0
                        ? null
                        : '${e.title} x${e.soldQuantity} /USP:${e.sellprice} /TSP:$Total ';
                  }).toList(),
                  'Date': date,
                  'Total': total,
                  'got': got,
                }
              ]);
    }
  }

  Future<void> clearHistory() async {
    await updateStats(title: 'History', content: []);
  }
}
