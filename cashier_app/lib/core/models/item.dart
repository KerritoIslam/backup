class Item {
  final String id;
  final String title;
  final double? buyprice;
  final double? sellprice;
  final int? quantity;
  final int? soldQuantity;
  final int? totalSoldQuantity;
  final String? imageUrl;
  final List<String> typeIds;

  const Item({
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

  // Factory constructor for creating Item from JSON
  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] as String,
      title: json['title'] as String,
      buyprice: (json['buyprice'] as num?)?.toDouble(),
      sellprice: (json['sellprice'] as num?)?.toDouble(),
      quantity: json['quantity'] as int?,
      soldQuantity: json['soldQuantity'] as int?,
      totalSoldQuantity: json['totalSoldQuantity'] as int?,
      imageUrl: json['imageUrl'] as String?,
      typeIds: (json['typeIds'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'buyprice': buyprice,
      'sellprice': sellprice,
      'quantity': quantity,
      'soldQuantity': soldQuantity,
      'totalSoldQuantity': totalSoldQuantity,
      'imageUrl': imageUrl,
      'typeIds': typeIds,
    };
  }

  // Copy with method for immutable updates
  Item copyWith({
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
    return Item(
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

  // Calculate profit margin
  double? get profitMargin {
    if (buyprice == null || sellprice == null || buyprice == 0) return null;
    return ((sellprice! - buyprice!) / buyprice!) * 100;
  }

  // Calculate total profit
  double? get totalProfit {
    if (buyprice == null || sellprice == null || soldQuantity == null) return null;
    return (sellprice! - buyprice!) * soldQuantity!;
  }

  // Check if item is in stock
  bool get isInStock => quantity != null && quantity! > 0;

  // Get available quantity
  int get availableQuantity => quantity ?? 0;

  // Check if item belongs to a specific type
  bool belongsToType(String typeId) => typeIds.contains(typeId);

  // Check if item belongs to any of the given types
  bool belongsToAnyType(List<String> typeIds) {
    return this.typeIds.any((id) => typeIds.contains(id));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Item && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Item(id: $id, title: $title, quantity: $quantity, typeIds: $typeIds)';
  }
} 