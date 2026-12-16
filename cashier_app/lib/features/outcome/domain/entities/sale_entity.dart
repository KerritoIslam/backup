import '../../../core/domain/entities/item_entity.dart';
import '../../../core/domain/entities/client_entity.dart';

class SaleEntity {
  final String id;
  final List<ItemEntity> items;
  final double totalAmount;
  final double receivedAmount;
  final DateTime saleDate;
  final ClientEntity client;
  final String sellerName;

  const SaleEntity({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.receivedAmount,
    required this.saleDate,
    required this.client,
    required this.sellerName,
  });

  // Copy with method for immutable updates
  SaleEntity copyWith({
    String? id,
    List<ItemEntity>? items,
    double? totalAmount,
    double? receivedAmount,
    DateTime? saleDate,
    ClientEntity? client,
    String? sellerName,
  }) {
    return SaleEntity(
      id: id ?? this.id,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      receivedAmount: receivedAmount ?? this.receivedAmount,
      saleDate: saleDate ?? this.saleDate,
      client: client ?? this.client,
      sellerName: sellerName ?? this.sellerName,
    );
  }

  // Calculate remaining debt
  double get remainingDebt => totalAmount - receivedAmount;

  // Check if sale is fully paid
  bool get isFullyPaid => receivedAmount >= totalAmount;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SaleEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'SaleEntity(id: $id, totalAmount: $totalAmount, client: ${client.title})';
  }
} 