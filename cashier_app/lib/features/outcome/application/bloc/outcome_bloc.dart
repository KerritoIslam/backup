import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

// Placeholder events and states for outcome feature
abstract class OutcomeEvent extends Equatable {
  const OutcomeEvent();
  @override
  List<Object?> get props => [];
}

abstract class OutcomeState extends Equatable {
  const OutcomeState();
  @override
  List<Object?> get props => [];
}

class OutcomeInitial extends OutcomeState {}

class OutcomeBloc extends Bloc<OutcomeEvent, OutcomeState> {
  OutcomeBloc() : super(OutcomeInitial()) {
    // TODO: Implement outcome events
  }
} 