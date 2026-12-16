import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String? name;
  final String? role;
  final Timestamp? date;
  final num? totalIncome;

  const AppUser({
    required this.uid,
    this.name,
    this.role,
    this.date,
    this.totalIncome,
  });

  // Factory constructor for creating AppUser from Firebase User
  factory AppUser.fromFirebaseUser(dynamic user) {
    return AppUser(uid: user.uid as String);
  }

  // Factory constructor for creating AppUser from Firestore document
  factory AppUser.fromFirestore(Map<String, dynamic> data, String uid) {
    return AppUser(
      uid: uid,
      name: data['Title'] as String?,
      role: data['role'] as String?,
      date: data['date'] as Timestamp?,
      totalIncome: data['totalIncome'] as num?,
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
  AppUser copyWith({
    String? uid,
    String? name,
    String? role,
    Timestamp? date,
    num? totalIncome,
  }) {
    return AppUser(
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
    return other is AppUser && other.uid == uid;
  }

  @override
  int get hashCode => uid.hashCode;

  @override
  String toString() {
    return 'AppUser(uid: $uid, name: $name, role: $role)';
  }
} 