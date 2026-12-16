import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    super.name,
    super.role,
    super.date,
    super.totalIncome,
  });

  // Factory constructor for creating UserModel from Firebase User
  factory UserModel.fromFirebaseUser(dynamic user) {
    return UserModel(uid: user.uid as String);
  }

  // Factory constructor for creating UserModel from Firestore document
  factory UserModel.fromFirestore(Map<String, dynamic> data, String uid) {
    print('Creating UserModel from Firestore data: $data');
    final name = data['Title'] as String?;
    final role = data['role'] as String?;
    final dateTimestamp = data['date'] as Timestamp?;
    final totalIncome = data['totalIncome'] as num?;
    
    print('Extracted data - name: $name, role: $role, date: $dateTimestamp, totalIncome: $totalIncome');
    
    return UserModel(
      uid: uid,
      name: name,
      role: role,
      date: dateTimestamp?.toDate(),
      totalIncome: totalIncome?.toDouble(),
    );
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'Title': name,
      'role': role,
      'date': date,
      'totalIncome': totalIncome,
    };
  }

  // Convert UserEntity to UserModel
  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      uid: entity.uid,
      name: entity.name,
      role: entity.role,
      date: entity.date,
      totalIncome: entity.totalIncome,
    );
  }

  // Convert UserModel to UserEntity
  UserEntity toEntity() {
    print('Converting UserModel to UserEntity - name: $name, uid: $uid');
    final entity = UserEntity(
      uid: uid,
      name: name,
      role: role,
      date: date,
      totalIncome: totalIncome,
    );
    print('Created UserEntity - name: ${entity.name}');
    return entity;
  }
} 