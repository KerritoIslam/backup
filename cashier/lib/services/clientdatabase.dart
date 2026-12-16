import 'package:cloud_firestore/cloud_firestore.dart';

class ClientDataBaseService {
  String? clientID;
  ClientDataBaseService({this.clientID});

  final CollectionReference clientCollection =
      FirebaseFirestore.instance.collection('clients');

  Future<String> addClient({
    required String title,
    String? phone,
   
    List<dynamic>? editedItems,
    required double dept,
  }) async {
    try {
      final docRef = await clientCollection.add({
        'Title': title,
        'Phone': phone,
        
        'EditedItems': editedItems,
        'Dept': dept,
      });
      return docRef.id;
    } catch (e) {
      // Handle the error here
      print('Error adding client: $e');
      return '';
    }
  }

  Future<void> updateClient({
    required String id,
    required String title,
    required double dept,
    String? phone,
    
    List<dynamic>? editedItems,
  }) async {
    await clientCollection.doc(id).set({
      'Title': title,
      'Phone': phone,
      
      'EditedItems': editedItems,
      'Dept': dept,
    });
  }

  Stream<QuerySnapshot> get clients {
    try {
      return clientCollection.snapshots();
    } catch (e) {
      // Handle the error here
      print('Error getting clients: $e');
      return Stream.empty();
    }
  }
}
