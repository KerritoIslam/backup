import 'package:cashier/features/items/domain/entities/item_entity.dart';

abstract class ItemsRepository {
  Stream<List<ItemEntity>> getItems();
  Future<void> addItem(ItemEntity item);
  Future<void> updateItem(ItemEntity item);
  Future<void> deleteItem(String id);
} 