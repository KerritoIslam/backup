import 'package:equatable/equatable.dart';

class ItemEntity extends Equatable {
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

  @override
  List<Object?> get props => [id, title, buyprice, sellprice, quantity, soldQuantity, totalSoldQuantity, imageUrl, typeIds];
} 