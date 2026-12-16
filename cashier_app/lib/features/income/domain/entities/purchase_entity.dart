import '../../../core/domain/entities/item_entity.dart';

class PurchaseEntity {
  final String id;
  final List<ItemEntity> items;
  final double totalAmount;
  final DateTime purchaseDate;
  final String sellerName;

  const PurchaseEntity({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.purchaseDate,
    required this.sellerName,
  });

  // Copy with method for immutable updates
  PurchaseEntity copyWith({
    String? id,
    List<ItemEntity>? items,
    double? totalAmount,
    DateTime? purchaseDate,
    String? sellerName,
  }) {
    return PurchaseEntity(
      id: id ?? this.id,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      sellerName: sellerName ?? this.sellerName,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PurchaseEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'PurchaseEntity(id: $id, totalAmount: $totalAmount, items: ${items.length})';
  }
} 