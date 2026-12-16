import 'package:cashier/features/items/data/datasources/items_remote_datasource.dart';
import 'package:cashier/features/items/data/models/item_model.dart';
import 'package:cashier/features/items/domain/entities/item_entity.dart';
import 'package:cashier/features/items/domain/repositories/items_repository.dart';

class ItemsRepositoryImpl implements ItemsRepository {
  final ItemsRemoteDataSource _remoteDataSource;

  ItemsRepositoryImpl(this._remoteDataSource);

  @override
  Stream<List<ItemEntity>> getItems() {
    return _remoteDataSource.getItems().map((itemModels) {
      return itemModels.map((model) => ItemEntity(
        id: model.id,
        title: model.title,
        buyprice: model.buyprice,
        sellprice: model.sellprice,
        quantity: model.quantity,
        totalSoldQuantity: model.totalSoldQuantity,
        imageUrl: model.imageUrl,
        typeIds: model.typeIds,
      )).toList();
    });
  }

  @override
  Future<void> addItem(ItemEntity item) async {
    final itemModel = ItemModel(
      id: item.id,
      title: item.title,
      buyprice: item.buyprice,
      sellprice: item.sellprice,
      quantity: item.quantity,
      totalSoldQuantity: item.totalSoldQuantity,
      imageUrl: item.imageUrl,
      typeIds: item.typeIds,
    );
    await _remoteDataSource.addItem(itemModel);
  }

  @override
  Future<void> updateItem(ItemEntity item) async {
    final itemModel = ItemModel(
      id: item.id,
      title: item.title,
      buyprice: item.buyprice,
      sellprice: item.sellprice,
      quantity: item.quantity,
      totalSoldQuantity: item.totalSoldQuantity,
      imageUrl: item.imageUrl,
      typeIds: item.typeIds,
    );
    await _remoteDataSource.updateItem(itemModel);
  }

  @override
  Future<void> deleteItem(String id) async {
    await _remoteDataSource.deleteItem(id);
  }
} 