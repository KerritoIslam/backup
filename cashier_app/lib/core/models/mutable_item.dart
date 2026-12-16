import 'item.dart';

/// Mutable wrapper for Item model to maintain backward compatibility
/// This should be used only in places where the existing code needs to modify item properties
class MutableItem {
  String id;
  String title;
  double? buyprice;
  double? sellprice;
  int? quantity;
  int? soldQuantity;
  int? totalSoldQuantity;
  String? imageUrl;
  List<String> typeIds;

  MutableItem({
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

  // Factory constructor from Item
  factory MutableItem.fromItem(Item item) {
    return MutableItem(
      id: item.id,
      title: item.title,
      buyprice: item.buyprice,
      sellprice: item.sellprice,
      quantity: item.quantity,
      soldQuantity: item.soldQuantity,
      totalSoldQuantity: item.totalSoldQuantity,
      imageUrl: item.imageUrl,
      typeIds: item.typeIds,
    );
  }

  // Convert to Item
  Item toItem() {
    return Item(
      id: id,
      title: title,
      buyprice: buyprice,
      sellprice: sellprice,
      quantity: quantity,
      soldQuantity: soldQuantity,
      totalSoldQuantity: totalSoldQuantity,
      imageUrl: imageUrl,
      typeIds: typeIds,
    );
  }

  // Factory constructor from JSON
  factory MutableItem.fromJson(Map<String, dynamic> json) {
    return MutableItem(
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

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MutableItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'MutableItem(id: $id, title: $title, quantity: $quantity)';
  }
} 