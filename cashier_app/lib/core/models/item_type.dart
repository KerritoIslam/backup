import 'package:cloud_firestore/cloud_firestore.dart';

class ItemType {
  final String id;
  final String name;
  final String iconName;
  final int itemCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ItemType({
    required this.id,
    required this.name,
    required this.iconName,
    this.itemCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  // Factory constructor for creating ItemType from Firestore document
  factory ItemType.fromFirestore(Map<String, dynamic> data, String id) {
    return ItemType(
      id: id,
      name: data['name'] as String,
      iconName: data['iconName'] as String,
      itemCount: data['itemCount'] as int? ?? 0,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'iconName': iconName,
      'itemCount': itemCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Copy with method for immutable updates
  ItemType copyWith({
    String? id,
    String? name,
    String? iconName,
    int? itemCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ItemType(
      id: id ?? this.id,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      itemCount: itemCount ?? this.itemCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ItemType && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ItemType(id: $id, name: $name, iconName: $iconName, itemCount: $itemCount)';
  }
} 