import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

// Placeholder events and states for stock feature
abstract class StockEvent extends Equatable {
  const StockEvent();
  @override
  List<Object?> get props => [];
}

abstract class StockState extends Equatable {
  const StockState();
  @override
  List<Object?> get props => [];
}

class StockInitial extends StockState {}

class StockBloc extends Bloc<StockEvent, StockState> {
  StockBloc() : super(StockInitial()) {
    // TODO: Implement stock events
  }
} 