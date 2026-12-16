import 'package:equatable/equatable.dart';

class PrintingItem extends Equatable {
  final String title;
  final int soldQuantity;
  final double unitPrice;
  final double lineTotal;

  const PrintingItem({
    required this.title,
    required this.soldQuantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  @override
  List<Object?> get props => [title, soldQuantity, unitPrice, lineTotal];
} 