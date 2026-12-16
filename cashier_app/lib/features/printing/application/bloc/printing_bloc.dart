import 'package:flutter_bloc/flutter_bloc.dart';
import 'printing_event.dart';
import 'printing_state.dart';
import '../../domain/models/printing_cart.dart';
import '../../domain/models/printer_info.dart';

class PrintingBloc extends Bloc<PrintingEvent, PrintingState> {
  PrintingBloc() : super(const PrintingState()) {
    on<LoadCartData>((event, emit) {
      print('PrintingBloc - LoadCartData event:');
      print('  Cart total: ${event.cart.total}');
      print('  Cart paid: ${event.cart.paid}');
      print('  Cart debt: ${event.cart.debt}');
      print('  Cart oldDebt: ${event.cart.oldDebt}');
      print('  Cart newDebt: ${event.cart.newDebt}');
      print('  Cart client name: ${event.cart.client.name}');
      print('  Cart seller name: ${event.cart.seller.name}');
      emit(state.copyWith(cart: event.cart));
    });
    on<ConnectToPrinter>((event, emit) async {
      // TODO: Implement Bluetooth connection logic
      emit(state.copyWith(printer: event.printer, isConnected: true));
    });
    on<DisconnectPrinter>((event, emit) async {
      // TODO: Implement Bluetooth disconnect logic
      emit(state.copyWith(isConnected: false));
    });
    on<RefreshPrinterStatus>((event, emit) async {
      // TODO: Implement status refresh logic
    });
    on<PrintReceipt>((event, emit) async {
      emit(state.copyWith(status: PrintingStatus.printing));
      try {
        // TODO: Implement printing logic
        emit(state.copyWith(status: PrintingStatus.success));
      } catch (e) {
        emit(state.copyWith(status: PrintingStatus.error, errorMessage: e.toString()));
      }
    });
  }
} 