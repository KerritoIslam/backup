import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Stream<UserModel?> get userStream;
  UserModel? get currentUser;
  Future<UserModel?> signInWithEmailAndPassword(String email, String password);
  Future<UserModel?> registerWithEmailAndPassword(String email, String password);
  Future<void> signOut();
  Future<void> updateUserData({
    required String uid,
    required String role,
    required String name,
    required Timestamp date,
    required num totalIncome,
  });
  Future<UserModel?> getUserData(String uid);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference _rolesCollection = 
      FirebaseFirestore.instance.collection('roles');

  @override
  Stream<UserModel?> get userStream {
    return _auth.authStateChanges().asyncMap((User? user) async {
      print('Firebase auth state change - user: ${user?.uid}');
      
      if (user == null) {
        print('Firebase user is null - user is unauthenticated');
        return null;
      }
      
      // Try to get user data from Firestore
      try {
        final userData = await getUserData(user.uid);
        if (userData != null) {
          print('User data from Firestore: ${userData.name}');
          return userData;
        } else {
          print('No user data found in Firestore for UID: ${user.uid}');
          // Return basic user model if no Firestore data
          return UserModel(uid: user.uid);
        }
      } catch (e) {
        print('Error fetching user data: $e');
        // Return basic user model on error
        return UserModel(uid: user.uid);
      }
    });
  }

  @override
  UserModel? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    
    // For currentUser, we need to fetch data asynchronously
    // This is a limitation, but we'll handle it in the repository
    return UserModel(uid: user.uid);
  }

  @override
  Future<UserModel?> signInWithEmailAndPassword(String email, String password) async {
    try {
      print('Attempting sign in with email: $email');
      UserCredential result = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      UserModel? user = result.user == null
          ? null
          : UserModel(uid: result.user!.uid);
      return user;
    } catch (e, stack) {
      print('Sign in error for email $email: $e');
      print('Stack trace: $stack');
      return null;
    }
  }

  @override
  Future<UserModel?> registerWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      UserModel? user = result.user == null
          ? null
          : UserModel(uid: result.user!.uid, name: email.split('@')[0]);
      return user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    print('Data source signOut called');
    try {
      await _auth.signOut();
      print('Data source signOut completed successfully');
    } catch (e) {
      print('Data source signOut error: $e');
      rethrow;
    }
  }

  @override
  Future<void> updateUserData({
    required String uid,
    required String role,
    required String name,
    required Timestamp date,
    required num totalIncome,
  }) async {
    return await _rolesCollection.doc(uid).set({
      'role': role,
      'Title': name,
      'date': date,
      'totalIncome': totalIncome
    });
  }

  @override
  Future<UserModel?> getUserData(String uid) async {
    try {
      print('Getting user data for UID: $uid');
      final doc = await _rolesCollection.doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        print('Firestore data: $data');
        final userModel = UserModel.fromFirestore(data, uid);
        print('Created UserModel: ${userModel.name}');
        return userModel;
      } else {
        print('No document found in Firestore for UID: $uid');
        return null;
      }
    } catch (e) {
      print('Get user data failed: $e');
      return null;
    }
  }
} 