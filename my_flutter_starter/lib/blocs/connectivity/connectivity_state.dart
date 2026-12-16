import 'package:equatable/equatable.dart';

/// Connectivity states
abstract class ConnectivityState extends Equatable {
  const ConnectivityState();

  @override
  List<Object?> get props => [];
}

class ConnectivityInitial extends ConnectivityState {}

class ConnectivityOnline extends ConnectivityState {
  final String connectionType; // wifi, mobile, etc.
  
  const ConnectivityOnline(this.connectionType);

  @override
  List<Object?> get props => [connectionType];
}

class ConnectivityOffline extends ConnectivityState {}
