import '../../../core/domain/entities/item_entity.dart';

class StockItemEntity extends ItemEntity {
  final bool isLowStock;
  final bool isOutOfStock;
  final double totalValue;

  const StockItemEntity({
    required super.id,
    required super.title,
    super.buyprice,
    super.sellprice,
    super.quantity,
    super.totalSoldQuantity,
    super.soldQuantity,
    super.imageUrl,
    super.typeIds,
    required this.isLowStock,
    required this.isOutOfStock,
    required this.totalValue,
  });

  // Factory constructor from ItemEntity
  factory StockItemEntity.fromItemEntity(ItemEntity item) {
    final quantity = item.quantity ?? 0;
    final buyPrice = item.buyprice ?? 0;
    
    return StockItemEntity(
      id: item.id,
      title: item.title,
      buyprice: item.buyprice,
      sellprice: item.sellprice,
      quantity: item.quantity,
      totalSoldQuantity: item.totalSoldQuantity,
      soldQuantity: item.soldQuantity,
      imageUrl: item.imageUrl,
      typeIds: item.typeIds,
      isLowStock: quantity < 10,
      isOutOfStock: quantity <= 0,
      totalValue: quantity * buyPrice,
    );
  }

  // Copy with method for immutable updates
  @override
  StockItemEntity copyWith({
    String? id,
    String? title,
    double? buyprice,
    double? sellprice,
    int? quantity,
    int? totalSoldQuantity,
    int? soldQuantity,
    String? imageUrl,
    List<String>? typeIds,
    bool? isLowStock,
    bool? isOutOfStock,
    double? totalValue,
  }) {
    return StockItemEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      buyprice: buyprice ?? this.buyprice,
      sellprice: sellprice ?? this.sellprice,
      quantity: quantity ?? this.quantity,
      totalSoldQuantity: totalSoldQuantity ?? this.totalSoldQuantity,
      soldQuantity: soldQuantity ?? this.soldQuantity,
      imageUrl: imageUrl ?? this.imageUrl,
      typeIds: typeIds ?? this.typeIds,
      isLowStock: isLowStock ?? this.isLowStock,
      isOutOfStock: isOutOfStock ?? this.isOutOfStock,
      totalValue: totalValue ?? this.totalValue,
    );
  }

  // Convert back to ItemEntity
  ItemEntity toItemEntity() {
    return ItemEntity(
      id: id,
      title: title,
      buyprice: buyprice,
      sellprice: sellprice,
      quantity: quantity,
      totalSoldQuantity: totalSoldQuantity,
      soldQuantity: soldQuantity,
      imageUrl: imageUrl,
      typeIds: typeIds,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StockItemEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'StockItemEntity(id: $id, title: $title, quantity: $quantity, totalValue: $totalValue)';
  }
} 