import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:cashier/features/items/application/bloc/items_event.dart';
import 'package:cashier/features/items/application/bloc/items_state.dart';
import 'package:cashier/features/items/domain/repositories/items_repository.dart';
import 'package:cashier/features/items/domain/entities/item_entity.dart';

class ItemsBloc extends Bloc<ItemsEvent, ItemsState> {
  final ItemsRepository _repository;
  StreamSubscription<List<ItemEntity>>? _itemsSubscription;

  ItemsBloc(this._repository) : super(ItemsInitial()) {
    on<LoadItems>(_onLoadItems);
    on<AddItem>(_onAddItem);
    on<UpdateItem>(_onUpdateItem);
    on<DeleteItem>(_onDeleteItem);
  }

  Future<void> _onLoadItems(LoadItems event, Emitter<ItemsState> emit) async {
    emit(ItemsLoading());
    
    await _itemsSubscription?.cancel();
    _itemsSubscription = _repository.getItems().listen(
      (items) {
        emit(ItemsLoaded(items));
      },
      onError: (error) {
        emit(ItemsError(error.toString()));
      },
    );
  }

  Future<void> _onAddItem(AddItem event, Emitter<ItemsState> emit) async {
    try {
      await _repository.addItem(event.item);
      emit(const ItemOperationSuccess('تم إضافة المنتج بنجاح'));
    } catch (error) {
      emit(ItemsError(error.toString()));
    }
  }

  Future<void> _onUpdateItem(UpdateItem event, Emitter<ItemsState> emit) async {
    try {
      await _repository.updateItem(event.item);
      emit(const ItemOperationSuccess('تم تحديث المنتج بنجاح'));
    } catch (error) {
      emit(ItemsError(error.toString()));
    }
  }

  Future<void> _onDeleteItem(DeleteItem event, Emitter<ItemsState> emit) async {
    try {
      await _repository.deleteItem(event.id);
      emit(const ItemOperationSuccess('تم حذف المنتج بنجاح'));
    } catch (error) {
      emit(ItemsError(error.toString()));
    }
  }

  @override
  Future<void> close() {
    _itemsSubscription?.cancel();
    return super.close();
  }
} 