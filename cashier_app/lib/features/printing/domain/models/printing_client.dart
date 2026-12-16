import 'package:equatable/equatable.dart';

class PrintingClient extends Equatable {
  final String id;
  final String name;
  final String? phone;
  final double debt;

  const PrintingClient({
    required this.id,
    required this.name,
    this.phone,
    required this.debt,
  });

  @override
  List<Object?> get props => [id, name, phone, debt];
} 