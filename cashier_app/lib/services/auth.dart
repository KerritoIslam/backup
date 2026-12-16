import 'package:cashier/core/models/app_user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cashier/services/worker_earnings_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference rolesCollection = FirebaseFirestore.instance.collection('roles');
  //sign in with email and password
  Future<AppUser?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      AppUser? user = result.user == null
          ? null
          : AppUser(
              uid: result.user!.uid,
            );
      return user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  //register with email and password
  Future<AppUser?> registerWithEmailAndPassword(
      String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      AppUser? user = result.user == null
          ? null
          : AppUser(uid: result.user!.uid, name: email.split('@')[0]);
      return user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

// stream of user
  Stream<AppUser?> get user {
    return _auth
        .authStateChanges()
        .map((User? user) => user == null ? null : AppUser(uid: user.uid));
  }

  //sign out
  Future signOut() async {
    try {
      return await _auth.signOut();
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<void> updateUserData(
      {required String uid,
      required String role,
      required String name,
      required Timestamp date,
      required num totalincome}) async {
    await rolesCollection.doc(uid).set({
      'role': role,
      'Title': name,
      'date': date,
      'totalIncome': totalincome
    });
    
    // Initialize worker earnings tracking if this is a new worker
    if (role == 'worker') {
      try {
        await WorkerEarningsService.initializeWorkerEarnings(uid);
        print('Initialized earnings tracking for new worker: $name');
      } catch (e) {
        print('Error initializing worker earnings: $e');
        // Don't fail the user creation if earnings initialization fails
      }
    }
  }
}
