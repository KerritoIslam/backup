import 'package:equatable/equatable.dart';
import 'printing_item.dart';
import 'printing_user.dart';
import 'printing_client.dart';

class PrintingCart extends Equatable {
  final List<PrintingItem> items;
  final double total;
  final double paid;
  final double rest;
  final PrintingClient client;
  final PrintingUser seller;
  final double debt;
  final double oldDebt;
  final double newDebt;

  const PrintingCart({
    required this.items,
    required this.total,
    required this.paid,
    required this.rest,
    required this.client,
    required this.seller,
    required this.debt,
    required this.oldDebt,
    required this.newDebt,
  });

  @override
  List<Object?> get props => [items, total, paid, rest, client, seller, debt, oldDebt, newDebt];
} 