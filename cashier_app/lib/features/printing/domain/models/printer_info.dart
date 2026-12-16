import 'package:equatable/equatable.dart';

class PrinterInfo extends Equatable {
  final String id;
  final String name;
  final String model;
  final int? battery;
  final String? address;

  const PrinterInfo({
    required this.id,
    required this.name,
    required this.model,
    this.battery,
    this.address,
  });

  @override
  List<Object?> get props => [id, name, model, battery, address];
} 