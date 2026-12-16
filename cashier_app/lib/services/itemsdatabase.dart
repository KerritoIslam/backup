import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class DatabaseService {
  String? id;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  DatabaseService({this.id});

  final CollectionReference itemCollection =
      FirebaseFirestore.instance.collection('item');
  Future<String> addItem({
    required String title,
    double? buyprice,
    double? sellprice,
    int? quantity,
    int? totalSoldQuantity,
    String? imageUrl,
    List<String>? typeIds,
  }) async {
    try {
      final docRef = await itemCollection.add({
        'Title': title,
        'BuyPrice': buyprice,
        'SellPrice': sellprice,
        'Quantity': quantity,
        'TotalSoldQuantity': totalSoldQuantity,
        'imageUrl': imageUrl,
        'typeIds': typeIds ?? [],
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
    int? quantity,
    int? totalSoldQuantity,
    String? imageUrl,
    List<String>? typeIds,
  }) async {
    await itemCollection.doc(id).set({
      'Title': title,
      'BuyPrice': buyprice,
      'SellPrice': sellprice,
      'Quantity': quantity,
      'TotalSoldQuantity': totalSoldQuantity,
      'imageUrl': imageUrl,
      'typeIds': typeIds ?? [],
    });
  }

  Future<void> deleteItem(String id) async {
    await itemCollection.doc(id).delete();
  }

  dynamic getDataFromId(String id, String field) async {
    final doc = await itemCollection.doc(id).get();
    final data = doc.data() as Map<String, dynamic>?;
    return data?[field];
  }

  // Image upload methods
  Future<String?> pickAndUploadImage() async {
    try {
      // Pick image from gallery
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image == null) return null;

      // Upload to Firebase Storage
      final String fileName = 'items/${DateTime.now().millisecondsSinceEpoch}_${image.name}';
      final Reference storageRef = _storage.ref().child(fileName);
      
      final UploadTask uploadTask = storageRef.putFile(File(image.path));
      final TaskSnapshot snapshot = await uploadTask;
      
      // Get download URL
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  Future<String?> pickAndUploadImageFromCamera() async {
    try {
      // Pick image from camera
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (image == null) return null;

      // Upload to Firebase Storage
      final String fileName = 'items/${DateTime.now().millisecondsSinceEpoch}_${image.name}';
      final Reference storageRef = _storage.ref().child(fileName);
      
      final UploadTask uploadTask = storageRef.putFile(File(image.path));
      final TaskSnapshot snapshot = await uploadTask;
      
      // Get download URL
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }
}
