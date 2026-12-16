import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_user.dart';

/// Mutable wrapper for AppUser model to maintain backward compatibility
/// This should be used only in places where the existing code needs to modify user properties
class MutableAppUser {
  String uid;
  String? name;
  String? role;
  Timestamp? date;
  num? totalIncome;

  MutableAppUser({
    required this.uid,
    this.role,
    this.name,
    this.date,
    this.totalIncome,
  });

  // Convert from immutable AppUser
  factory MutableAppUser.fromAppUser(AppUser user) {
    return MutableAppUser(
      uid: user.uid,
      name: user.name,
      role: user.role,
      date: user.date,
      totalIncome: user.totalIncome,
    );
  }

  // Convert to immutable AppUser
  AppUser toAppUser() {
    return AppUser(
      uid: uid,
      name: name,
      role: role,
      date: date,
      totalIncome: totalIncome,
    );
  }

  // Factory constructor for creating MutableAppUser from Firestore document
  factory MutableAppUser.fromFirestore(Map<String, dynamic> data, String uid) {
    return MutableAppUser(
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

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MutableAppUser && other.uid == uid;
  }

  @override
  int get hashCode => uid.hashCode;

  @override
  String toString() {
    return 'MutableAppUser(uid: $uid, name: $name, role: $role)';
  }
} 