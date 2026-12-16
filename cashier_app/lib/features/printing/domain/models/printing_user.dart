import 'package:equatable/equatable.dart';

class PrintingUser extends Equatable {
  final String id;
  final String name;

  const PrintingUser({
    required this.id,
    required this.name,
  });

  @override
  List<Object?> get props => [id, name];
} 