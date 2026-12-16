import 'package:equatable/equatable.dart';
import '../../domain/models/printing_cart.dart';
import '../../domain/models/printer_info.dart';

enum PrintingStatus { idle, printing, success, error }

class PrintingState extends Equatable {
  final PrinterInfo? printer;
  final bool isConnected;
  final int? batteryLevel;
  final PrintingCart? cart;
  final PrintingStatus status;
  final String? errorMessage;

  const PrintingState({
    this.printer,
    this.isConnected = false,
    this.batteryLevel,
    this.cart,
    this.status = PrintingStatus.idle,
    this.errorMessage,
  });

  PrintingState copyWith({
    PrinterInfo? printer,
    bool? isConnected,
    int? batteryLevel,
    PrintingCart? cart,
    PrintingStatus? status,
    String? errorMessage,
  }) {
    return PrintingState(
      printer: printer ?? this.printer,
      isConnected: isConnected ?? this.isConnected,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      cart: cart ?? this.cart,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [printer, isConnected, batteryLevel, cart, status, errorMessage];
} 