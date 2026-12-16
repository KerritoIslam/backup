import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cashier/features/auth/domain/entities/user_entity.dart';
import 'package:cashier/features/auth/domain/repositories/auth_repository.dart';
import 'package:cashier/features/auth/data/datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl(this._remoteDataSource);

  @override
  Stream<UserEntity?> authStateChanges() {
    return _remoteDataSource.userStream.map((userModel) {
      print('Repository authStateChanges - userModel: ${userModel?.name ?? 'null'}');
      final entity = userModel?.toEntity();
      print('Repository authStateChanges - entity: ${entity?.name ?? 'null'}');
      return entity;
    });
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final currentUser = _remoteDataSource.currentUser;
    if (currentUser == null) {
      print('No current user found');
      return null;
    }
    
    print('Current user from data source: ${currentUser.uid}');
    
    // Fetch complete user data from Firestore
    try {
      final userData = await _remoteDataSource.getUserData(currentUser.uid);
      if (userData != null) {
        print('Current user data: ${userData.name}');
        final entity = userData.toEntity();
        print('Converted to entity: ${entity.name}');
        return entity;
      } else {
        print('No user data found in Firestore for UID: ${currentUser.uid}');
        final entity = currentUser.toEntity();
        print('Using basic user entity: ${entity.name}');
        return entity;
      }
    } catch (e) {
      print('Error fetching current user data: $e');
      final entity = currentUser.toEntity();
      print('Using basic user entity on error: ${entity.name}');
      return entity;
    }
  }

  @override
  Future<void> signIn(String email, String password) async {
    final user = await _remoteDataSource.signInWithEmailAndPassword(email, password);
    if (user != null) {
      print('User signed in successfully: ${user.uid}');
      // The auth state change will trigger the userStream to fetch complete data
    } else {
      throw Exception('Sign in failed');
    }
  }

  @override
  Future<void> signUp(String email, String password, String name) async {
    final user = await _remoteDataSource.registerWithEmailAndPassword(email, password);
    if (user != null) {
      print('User registered successfully: ${user.uid}');
      // Create user role data after successful registration
      await updateUserData(
        uid: user.uid,
        role: 'worker',
        name: name,
        date: DateTime.now(),
        totalIncome: 0,
      );
      print('User role data created for: $name');
    } else {
      throw Exception('Registration failed');
    }
  }

  @override
  Future<void> signOut() async {
    print('Repository signOut called');
    try {
      await _remoteDataSource.signOut();
      print('Repository signOut completed successfully');
    } catch (e) {
      print('Sign out failed: $e');
      rethrow;
    }
  }

  @override
  Future<void> updateUserData({
    required String uid,
    required String role,
    required String name,
    required DateTime date,
    required num totalIncome,
  }) async {
    try {
      await _remoteDataSource.updateUserData(
        uid: uid,
        role: role,
        name: name,
        date: Timestamp.fromDate(date),
        totalIncome: totalIncome,
      );
    } catch (e) {
      print('Update user data failed: $e');
      rethrow;
    }
  }

  @override
  Future<UserEntity?> getUserData(String uid) async {
    try {
      final userModel = await _remoteDataSource.getUserData(uid);
      return userModel?.toEntity();
    } catch (e) {
      print('Get user data failed: $e');
      return null;
    }
  }
} 