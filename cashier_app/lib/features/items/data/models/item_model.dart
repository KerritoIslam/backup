import 'package:cashier/features/items/domain/entities/item_entity.dart';

class ItemModel {
  final String id;
  final String title;
  final double? buyprice;
  final double? sellprice;
  final int? quantity;
  final int? totalSoldQuantity;
  final String? imageUrl;
  final List<String> typeIds;

  const ItemModel({
    required this.id,
    required this.title,
    this.buyprice,
    this.sellprice,
    this.quantity,
    this.totalSoldQuantity,
    this.imageUrl,
    this.typeIds = const [],
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'] as String,
      title: json['title'] as String,
      buyprice: (json['buyprice'] as num?)?.toDouble(),
      sellprice: (json['sellprice'] as num?)?.toDouble(),
      quantity: json['quantity'] as int?,
      totalSoldQuantity: json['totalSoldQuantity'] as int?,
      imageUrl: json['imageUrl'] as String?,
      typeIds: (json['typeIds'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'buyprice': buyprice,
      'sellprice': sellprice,
      'quantity': quantity,
      'totalSoldQuantity': totalSoldQuantity,
      'imageUrl': imageUrl,
      'typeIds': typeIds,
    };
  }
} 