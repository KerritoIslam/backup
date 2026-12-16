import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserEntity extends Equatable {
  final String uid;
  final String? name;
  final String? role;
  final DateTime? date;
  final double? totalIncome;

  const UserEntity({
    required this.uid,
    this.name,
    this.role,
    this.date,
    this.totalIncome,
  });

  @override
  List<Object?> get props => [uid, name, role, date, totalIncome];

  // Factory constructor for creating UserEntity from Firebase User
  factory UserEntity.fromFirebaseUser(dynamic user) {
    return UserEntity(uid: user.uid as String);
  }

  // Factory constructor for creating UserEntity from Firestore document
  factory UserEntity.fromFirestore(Map<String, dynamic> data, String uid) {
    return UserEntity(
      uid: uid,
      name: data['Title'] as String?,
      role: data['role'] as String?,
      date: data['date'] as DateTime?,
      totalIncome: data['totalIncome'] as double?,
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

  // Copy with method for immutable updates
  UserEntity copyWith({
    String? uid,
    String? name,
    String? role,
    DateTime? date,
    double? totalIncome,
  }) {
    return UserEntity(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      role: role ?? this.role,
      date: date ?? this.date,
      totalIncome: totalIncome ?? this.totalIncome,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity && other.uid == uid;
  }

  @override
  int get hashCode => uid.hashCode;

  @override
  String toString() {
    return 'UserEntity(uid: $uid, name: $name, role: $role)';
  }
} 