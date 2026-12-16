import 'package:cloud_firestore/cloud_firestore.dart';

class Rolesdatabase {
  String roleID;
  Rolesdatabase({required this.roleID});
  final _rolescollection = FirebaseFirestore.instance.collection('roles');

  Future<void> addRole({
    required String title,
    String? role,
  }) async {
    try {
      await _rolescollection.add({
        'Title': title,
        'role': role,
        'date': role == 'worker' ? Timestamp.now() : null,
        'totalIncome': role == 'worker' ? 0 : null
      });
    } catch (e) {
      // Handle the error here
      print('Error adding role: $e');
    }
  }

  Future<void> updateRole({
    required String title,
    String? role,
  }) async {
    await _rolescollection.doc(roleID).set({
      'Title': title,
      'role': role,
      'date': role == 'worker' ? Timestamp.now() : null,
      'totalIncome': role == 'worker' ? 0 : null,
    });
  }
}
