class ItemEntity {
  final String id;
  final String title;
  final double? buyprice;
  final double? sellprice;
  final int? quantity;
  final int? soldQuantity;
  final int? totalSoldQuantity;
  final String? imageUrl;
  final List<String> typeIds;

  const ItemEntity({
    required this.id,
    required this.title,
    this.buyprice,
    this.sellprice,
    this.quantity,
    this.soldQuantity,
    this.totalSoldQuantity,
    this.imageUrl,
    this.typeIds = const [],
  });

  // Copy with method for immutable updates
  ItemEntity copyWith({
    String? id,
    String? title,
    double? buyprice,
    double? sellprice,
    int? quantity,
    int? soldQuantity,
    int? totalSoldQuantity,
    String? imageUrl,
    List<String>? typeIds,
  }) {
    return ItemEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      buyprice: buyprice ?? this.buyprice,
      sellprice: sellprice ?? this.sellprice,
      quantity: quantity ?? this.quantity,
      soldQuantity: soldQuantity ?? this.soldQuantity,
      totalSoldQuantity: totalSoldQuantity ?? this.totalSoldQuantity,
      imageUrl: imageUrl ?? this.imageUrl,
      typeIds: typeIds ?? this.typeIds,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ItemEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ItemEntity(id: $id, title: $title, quantity: $quantity)';
  }
} 