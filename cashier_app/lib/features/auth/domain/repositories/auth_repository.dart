import 'package:cashier/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  // Get current user stream
  Stream<UserEntity?> authStateChanges();
  
  // Get current user
  Future<UserEntity?> getCurrentUser();
  
  // Sign in with email and password
  Future<void> signIn(String email, String password);
  
  // Register with email and password
  Future<void> signUp(String email, String password, String name);
  
  // Sign out
  Future<void> signOut();
  
  // Update user data
  Future<void> updateUserData({
    required String uid,
    required String role,
    required String name,
    required DateTime date,
    required num totalIncome,
  });
  
  // Get user data from Firestore
  Future<UserEntity?> getUserData(String uid);
} 