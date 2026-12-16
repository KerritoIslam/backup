import '../../../core/domain/entities/item_entity.dart';
import '../../../core/domain/entities/client_entity.dart';
import '../../domain/entities/sale_entity.dart';

class SaleModel extends SaleEntity {
  final double oldDebt;
  final double newDebt;

  const SaleModel({
    required super.id,
    required super.items,
    required super.totalAmount,
    required super.receivedAmount,
    required super.saleDate,
    required super.client,
    required super.sellerName,
    required this.oldDebt,
    required this.newDebt,
  });

  // Convert SaleEntity to SaleModel
  factory SaleModel.fromEntity(SaleEntity entity, {double oldDebt = 0.0, double newDebt = 0.0}) {
    return SaleModel(
      id: entity.id,
      items: entity.items,
      totalAmount: entity.totalAmount,
      receivedAmount: entity.receivedAmount,
      saleDate: entity.saleDate,
      client: entity.client,
      sellerName: entity.sellerName,
      oldDebt: oldDebt,
      newDebt: newDebt,
    );
  }

  // Convert SaleModel to SaleEntity
  SaleEntity toEntity() {
    return SaleEntity(
      id: id,
      items: items,
      totalAmount: totalAmount,
      receivedAmount: receivedAmount,
      saleDate: saleDate,
      client: client,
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
      }).toList(),
      'totalAmount': totalAmount,
      'receivedAmount': receivedAmount,
      'saleDate': saleDate,
      'client': {
        'id': client.id,
        'title': client.title,
        'phone': client.phone,
        'dept': client.dept,
      },
      'sellerName': sellerName,
      'oldDebt': oldDebt,
      'newDebt': newDebt,
    };
  }

  // Factory constructor for creating SaleModel from Firestore document
  factory SaleModel.fromFirestore(Map<String, dynamic> data, String id) {
    return SaleModel(
      id: id,
      items: (data['items'] as List<dynamic>).map((itemData) {
        return ItemEntity(
          id: itemData['id'] as String,
          title: itemData['title'] as String,
          buyprice: (itemData['buyprice'] as num?)?.toDouble(),
          sellprice: (itemData['sellprice'] as num?)?.toDouble(),
          quantity: itemData['quantity'] as int?,
          soldQuantity: itemData['soldQuantity'] as int?,
        );
      }).toList(),
      totalAmount: (data['totalAmount'] as num).toDouble(),
      receivedAmount: (data['receivedAmount'] as num).toDouble(),
      saleDate: (data['saleDate'] as DateTime),
      client: ClientEntity(
        id: data['client']['id'] as String,
        title: data['client']['title'] as String,
        phone: data['client']['phone'] as String?,
        dept: (data['client']['dept'] as num?)?.toDouble(),
      ),
      sellerName: data['sellerName'] as String,
      oldDebt: (data['oldDebt'] as num?)?.toDouble() ?? 0.0,
      newDebt: (data['newDebt'] as num?)?.toDouble() ?? 0.0,
    );
  }
} 