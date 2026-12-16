import 'package:equatable/equatable.dart';
import '../../domain/models/printing_cart.dart';
import '../../domain/models/printer_info.dart';

abstract class PrintingEvent extends Equatable {
  const PrintingEvent();
  @override
  List<Object?> get props => [];
}

class LoadCartData extends PrintingEvent {
  final PrintingCart cart;
  const LoadCartData(this.cart);
  @override
  List<Object?> get props => [cart];
}

class ConnectToPrinter extends PrintingEvent {
  final PrinterInfo printer;
  const ConnectToPrinter(this.printer);
  @override
  List<Object?> get props => [printer];
}

class DisconnectPrinter extends PrintingEvent {}
class RefreshPrinterStatus extends PrintingEvent {}
class PrintReceipt extends PrintingEvent {} 