import 'package:equatable/equatable.dart';

class ClientEntity extends Equatable {
  final String id;
  final String title;
  final String? phone;
  final double dept;
  final List<Map<String, dynamic>>? editedItems;

  const ClientEntity({
    required this.id,
    required this.title,
    this.phone,
    this.dept = 0.0,
    this.editedItems,
  });

  @override
  List<Object?> get props => [id, title, phone, dept, editedItems];
} 