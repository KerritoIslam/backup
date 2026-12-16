import '../../../core/domain/entities/item_entity.dart';
import '../../domain/entities/purchase_entity.dart';

class PurchaseModel extends PurchaseEntity {
  const PurchaseModel({
    required super.id,
    required super.items,
    required super.totalAmount,
    required super.purchaseDate,
    required super.sellerName,
  });

  // Convert PurchaseEntity to PurchaseModel
  factory PurchaseModel.fromEntity(PurchaseEntity entity) {
    return PurchaseModel(
      id: entity.id,
      items: entity.items,
      totalAmount: entity.totalAmount,
      purchaseDate: entity.purchaseDate,
      sellerName: entity.sellerName,
    );
  }

  // Convert PurchaseModel to PurchaseEntity
  PurchaseEntity toEntity() {
    return PurchaseEntity(
      id: id,
      items: items,
      totalAmount: totalAmount,
      purchaseDate: purchaseDate,
      sellerName: sellerName,
    );
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'items': items.map((item) => {
        'id': item.id,
        'title': item.title,
        'buyprice': item.buyprice,
        'sellprice': item.sellprice,
        'quantity': item.quantity,
        'soldQuantity': item.soldQuantity,
        'imageUrl': item.imageUrl,
        'typeIds': item.typeIds,
      }).toList(),
      'totalAmount': totalAmount,
      'purchaseDate': purchaseDate,
      'sellerName': sellerName,
    };
  }

  // Factory constructor for creating PurchaseModel from Firestore document
  factory PurchaseModel.fromFirestore(Map<String, dynamic> data, String id) {
    return PurchaseModel(
      id: id,
      items: (data['items'] as List<dynamic>).map((itemData) {
        return ItemEntity(
          id: itemData['id'] as String,
          title: itemData['title'] as String,
          buyprice: (itemData['buyprice'] as num?)?.toDouble(),
          sellprice: (itemData['sellprice'] as num?)?.toDouble(),
          quantity: itemData['quantity'] as int?,
          soldQuantity: itemData['soldQuantity'] as int?,
          imageUrl: itemData['imageUrl'] as String?,
          typeIds: (itemData['typeIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
        );
      }).toList(),
      totalAmount: (data['totalAmount'] as num).toDouble(),
      purchaseDate: (data['purchaseDate'] as DateTime),
      sellerName: data['sellerName'] as String,
    );
  }
} 