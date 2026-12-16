import 'package:equatable/equatable.dart';
import 'package:cashier/features/items/domain/entities/item_entity.dart';

abstract class ItemsEvent extends Equatable {
  const ItemsEvent();

  @override
  List<Object?> get props => [];
}

class LoadItems extends ItemsEvent {}

class AddItem extends ItemsEvent {
  final ItemEntity item;

  const AddItem(this.item);

  @override
  List<Object?> get props => [item];
}

class UpdateItem extends ItemsEvent {
  final ItemEntity item;

  const UpdateItem(this.item);

  @override
  List<Object?> get props => [item];
}

class DeleteItem extends ItemsEvent {
  final String id;

  const DeleteItem(this.id);

  @override
  List<Object?> get props => [id];
} 