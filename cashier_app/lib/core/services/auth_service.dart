import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import '../models/app_user.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference _rolesCollection = 
      FirebaseFirestore.instance.collection(AppConstants.rolesCollection);

  // Get current user stream
  Stream<AppUser?> get userStream {
    return _auth.authStateChanges().map((User? user) {
      if (user == null) return null;
      return AppUser.fromFirebaseUser(user);
    });
  }

  // Get current user
  AppUser? get currentUser {
    final user = _auth.currentUser;
    return user != null ? AppUser.fromFirebaseUser(user) : null;
  }

  // Sign in with email and password
  Future<AppUser?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      if (result.user != null) {
        return AppUser.fromFirebaseUser(result.user!);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      _logError('Sign in failed', e);
      rethrow;
    } catch (e) {
      _logError('Unexpected error during sign in', e);
      rethrow;
    }
  }

  // Register with email and password
  Future<AppUser?> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      if (result.user != null) {
        final name = email.split('@')[0];
        return AppUser(
          uid: result.user!.uid,
          name: name,
        );
      }
      return null;
    } on FirebaseAuthException catch (e) {
      _logError('Registration failed', e);
      rethrow;
    } catch (e) {
      _logError('Unexpected error during registration', e);
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      _logError('Sign out failed', e);
      rethrow;
    }
  }

  // Update user data
  Future<void> updateUserData({
    required String uid,
    required String role,
    required String name,
    required Timestamp date,
    required num totalIncome,
  }) async {
    try {
      final userData = {
        'role': role,
        'Title': name,
        'date': date,
        'totalIncome': totalIncome,
      };
      
      await _rolesCollection.doc(uid).set(userData);
    } catch (e) {
      _logError('Update user data failed', e);
      rethrow;
    }
  }

  // Get user data from Firestore
  Future<AppUser?> getUserData(String uid) async {
    try {
      final doc = await _rolesCollection.doc(uid).get();
      if (doc.exists) {
        return AppUser.fromFirestore(doc.data() as Map<String, dynamic>, uid);
      }
      return null;
    } catch (e) {
      _logError('Get user data failed', e);
      rethrow;
    }
  }

  // Delete user account
  Future<void> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.delete();
      }
    } catch (e) {
      _logError('Delete account failed', e);
      rethrow;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      _logError('Password reset failed', e);
      rethrow;
    }
  }

  // Validate email format
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Validate password strength
  static bool isValidPassword(String password) {
    return password.length >= AppConstants.minPasswordLength;
  }

  // Private method for error logging
  void _logError(String message, dynamic error) {
    if (kDebugMode) {
      print('AuthService Error: $message - $error');
    }
  }
} 